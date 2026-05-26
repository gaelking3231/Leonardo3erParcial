import os
import cv2
import numpy as np
import tensorflow as tf
import matplotlib.pyplot as plt
from glob import glob

def ben_graham_filter(image_path, target_size=224, sigmaX=10):
    """
    Applies Ben Graham's preprocessing filter to a fundus image.
    1. Reads and resizes the image to target_size x target_size.
    2. Blurs the image using Gaussian Blur to capture the local average illumination.
    3. Subtracts the local average and adds a baseline (128) to normalize illumination.
    4. Clips the values and returns the processed image.
    """
    # Read the image
    img = cv2.imread(image_path)
    if img is None:
        return None
    
    # Resize to target size (224x224 as required)
    img = cv2.resize(img, (target_size, target_size))
    
    # Apply Ben Graham's formula: processed = alpha * img + beta * blur + gamma
    # Here alpha = 4, beta = -4, gamma = 128
    blur = cv2.GaussianBlur(img, (0, 0), sigmaX)
    processed = cv2.addWeighted(img, 4, blur, -4, 128)
    
    # Optionally: mask out the outer black circle to avoid border artifacts
    # (fundus images are circular, the filter creates glowing borders at the edges)
    mask = np.zeros(processed.shape, dtype=np.uint8)
    cv2.circle(mask, (target_size // 2, target_size // 2), int(target_size * 0.48), (255, 255, 255), -1)
    processed = cv2.bitwise_and(processed, mask)
    
    return processed

def preprocess_dataset(src_dir="dataset/processed", dest_dir="dataset/preprocessed", target_size=224):
    """
    Applies the Ben Graham filter to the entire dataset of processed images
    and saves them in a new directory, optimizing future training speeds.
    """
    print("=" * 60)
    print(" PREPROCESAMIENTO MASIVO DE IMÁGENES (FILTRO BEN GRAHAM)")
    print("=" * 60)
    
    splits = ['train', 'val']
    classes = ['0_normal', '1_rd']
    
    for split in splits:
        for cls in classes:
            src_folder = os.path.join(src_dir, split, cls)
            dest_folder = os.path.join(dest_dir, split, cls)
            os.makedirs(dest_folder, exist_ok=True)
            
            image_paths = glob(os.path.join(src_folder, "*.png"))
            total_images = len(image_paths)
            print(f"\nProcesando {total_images} imágenes en '{split}/{cls}'...")
            
            count = 0
            for path in image_paths:
                img_name = os.path.basename(path)
                dest_path = os.path.join(dest_folder, img_name)
                
                # Check if already processed to save time
                if os.path.exists(dest_path):
                    count += 1
                    continue
                
                processed = ben_graham_filter(path, target_size=target_size)
                if processed is not None:
                    cv2.imwrite(dest_path, processed)
                    count += 1
                
                if count % 200 == 0:
                    print(f"  [{split.upper()}] Preprocesadas {count}/{total_images}...")
            
            print(f"[OK] Completado: {count}/{total_images} imágenes guardadas en '{dest_folder}'")

    print("\n[OK] ¡Todo el dataset fue preprocesado con éxito!")

def generate_comparison_plot(src_dir="dataset/processed", dest_dir="dataset/preprocessed", output_img="ia/preprocess_comparison.png"):
    """
    Generates a high-quality visualization comparing raw fundus images vs. preprocessed images
    showing highlighted blood vessels, exudates, and microaneurysms.
    """
    print("\nGenerando gráfica comparativa para validación visual...")
    
    classes = [('0_normal', 'Normal'), ('1_rd', 'Retinopatía Diabética')]
    fig, axes = plt.subplots(2, 4, figsize=(16, 8))
    
    col_idx = 0
    for cls_folder, cls_name in classes:
        # Get two random images from each class
        src_folder = os.path.join(src_dir, "train", cls_folder)
        img_paths = glob(os.path.join(src_folder, "*.png"))
        if len(img_paths) < 2:
            continue
            
        selected_paths = np.random.choice(img_paths, 2, replace=False)
        
        for path in selected_paths:
            img_name = os.path.basename(path)
            preprocessed_path = os.path.join(dest_dir, "train", cls_folder, img_name)
            
            # Read images
            raw_img = cv2.imread(path)
            raw_img = cv2.cvtColor(raw_img, cv2.COLOR_BGR2RGB)
            raw_img = cv2.resize(raw_img, (224, 224))
            
            prep_img = cv2.imread(preprocessed_path)
            prep_img = cv2.cvtColor(prep_img, cv2.COLOR_BGR2RGB)
            
            # Plot Raw
            axes[0, col_idx].imshow(raw_img)
            axes[0, col_idx].set_title(f"Original: {cls_name}", fontsize=10, fontweight='bold')
            axes[0, col_idx].axis('off')
            
            # Plot Preprocessed
            axes[1, col_idx].imshow(prep_img)
            axes[1, col_idx].set_title(f"Filtro Ben Graham: {cls_name}", fontsize=10, fontweight='bold')
            axes[1, col_idx].axis('off')
            
            col_idx += 1
            
    plt.tight_layout()
    os.makedirs(os.path.dirname(output_img), exist_ok=True)
    plt.savefig(output_img, dpi=300)
    plt.close()
    print(f"[OK] Gráfica comparativa guardada en: {os.path.abspath(output_img)}")

# -------------------------------------------------------------------------
# PIPELINE EFICIENTE DE TENSORFLOW (tf.data.Dataset)
# -------------------------------------------------------------------------

def load_and_preprocess_tf(file_path, label):
    """
    TensorFlow mapping function to read, decode, and normalize the image.
    Applies MobileNetV2 preprocessing (scales pixel values to [-1, 1]).
    """
    # Load image from path
    img = tf.io.read_file(file_path)
    # Decode as PNG (APTOS dataset is PNG)
    img = tf.image.decode_png(img, channels=3)
    # Convert to float32
    img = tf.image.convert_image_dtype(img, tf.float32)
    # Normalize to [-1, 1] for MobileNetV2 compatibility
    img = (img * 2.0) - 1.0
    
    return img, label

def augment_image(img, label):
    """
    Applies data augmentation techniques to the training dataset.
    """
    img = tf.image.random_flip_left_right(img)
    img = tf.image.random_flip_up_down(img)
    # Slight brightness adjustment
    img = tf.image.random_brightness(img, max_delta=0.1)
    
    return img, label

def get_dataset_pipelines(preprocessed_dir="dataset/preprocessed", batch_size=32):
    """
    Creates high-performance tf.data.Dataset pipelines for training and validation.
    Optimized with cache, batching, data augmentation, and prefetching.
    """
    print("\nConstruyendo pipelines de tf.data.Dataset...")
    
    # 1. Retrieve all paths and labels
    train_normal = glob(os.path.join(preprocessed_dir, "train", "0_normal", "*.png"))
    train_rd = glob(os.path.join(preprocessed_dir, "train", "1_rd", "*.png"))
    
    val_normal = glob(os.path.join(preprocessed_dir, "val", "0_normal", "*.png"))
    val_rd = glob(os.path.join(preprocessed_dir, "val", "1_rd", "*.png"))
    
    # Combine paths
    train_paths = train_normal + train_rd
    train_labels = [0] * len(train_normal) + [1] * len(train_rd)
    
    val_paths = val_normal + val_rd
    val_labels = [0] * len(val_normal) + [1] * len(val_rd)
    
    print(f"  Datos de Entrenamiento: {len(train_paths)} archivos")
    print(f"  Datos de Validación: {len(val_paths)} archivos")
    
    # Convert to TF constants
    train_paths_ds = tf.data.Dataset.from_tensor_slices(train_paths)
    train_labels_ds = tf.data.Dataset.from_tensor_slices(train_labels)
    
    val_paths_ds = tf.data.Dataset.from_tensor_slices(val_paths)
    val_labels_ds = tf.data.Dataset.from_tensor_slices(val_labels)
    
    # Zip paths and labels
    train_ds = tf.data.Dataset.zip((train_paths_ds, train_labels_ds))
    val_ds = tf.data.Dataset.zip((val_paths_ds, val_labels_ds))
    
    # 2. Apply TF parsing pipeline
    # Shuffle training paths before loading images to ensure high variance in each batch
    train_ds = train_ds.shuffle(buffer_size=len(train_paths))
    
    # Load and preprocess images on-the-fly (in parallel)
    train_ds = train_ds.map(load_and_preprocess_tf, num_parallel_calls=tf.data.AUTOTUNE)
    val_ds = val_ds.map(load_and_preprocess_tf, num_parallel_calls=tf.data.AUTOTUNE)
    
    # 3. Apply Data Augmentation only to training set
    train_ds = train_ds.map(augment_image, num_parallel_calls=tf.data.AUTOTUNE)
    
    # 4. Cache, Batch, and Prefetch for maximum performance
    # Cache processed tensors in memory so we don't reload from disk every epoch
    train_ds = train_ds.cache()
    train_ds = train_ds.batch(batch_size)
    train_ds = train_ds.prefetch(buffer_size=tf.data.AUTOTUNE)
    
    val_ds = val_ds.cache()
    val_ds = val_ds.batch(batch_size)
    val_ds = val_ds.prefetch(buffer_size=tf.data.AUTOTUNE)
    
    print("[OK] Pipelines creados exitosamente.")
    return train_ds, val_ds

if __name__ == "__main__":
    # 1. Run bulk preprocessing
    preprocess_dataset()
    
    # 2. Generate side-by-side visual validation
    generate_comparison_plot()
    
    # 3. Quick test of the pipeline
    train_ds, val_ds = get_dataset_pipelines()
    for images, labels in train_ds.take(1):
        print(f"\n[Prueba de Pipeline] Shape del batch de imágenes: {images.shape}")
        print(f"[Prueba de Pipeline] Shape del batch de etiquetas: {labels.shape}")
        print(f"[Prueba de Pipeline] Rango de píxeles: Min={tf.reduce_min(images):.4f}, Max={tf.reduce_max(images):.4f}")
