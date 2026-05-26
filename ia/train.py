import os
import numpy as np
import tensorflow as tf
import matplotlib.pyplot as plt
from sklearn.metrics import confusion_matrix, classification_report
import seaborn as sns

# Import our custom TF pipeline from preprocess.py
from preprocess import get_dataset_pipelines

def build_model(input_shape=(224, 224, 3)):
    """
    Builds the custom MobileNetV2 architecture for Transfer Learning.
    - Base: Frozen MobileNetV2 pre-trained on ImageNet.
    - Custom Head: GAP2D -> Dense(256, ReLU) -> Dropout(0.5) -> Dense(1, Sigmoid).
    """
    print("\nInicializando arquitectura del modelo (MobileNetV2 Transfer Learning)...")
    
    # 1. Load pre-trained MobileNetV2 base model
    base_model = tf.keras.applications.MobileNetV2(
        input_shape=input_shape,
        include_top=False,
        weights='imagenet'
    )
    
    # Freeze the base model layers to preserve pre-trained features
    base_model.trainable = False
    print(f"  [OK] Capas base congeladas: {len(base_model.layers)} capas.")
    
    # 2. Build the model architecture
    model = tf.keras.Sequential([
        base_model,
        tf.keras.layers.GlobalAveragePooling2D(),
        tf.keras.layers.Dense(256, activation='relu'),
        tf.keras.layers.Dropout(0.5), # Regularization to prevent overfitting
        tf.keras.layers.Dense(1, activation='sigmoid') # Binary output (0 to 1 probability)
    ])
    
    return model

def plot_training_history(history, output_path="ia/metrics_plot.png"):
    """
    Saves a high-quality visualization of the training history (Loss, Accuracy, Recall).
    """
    epochs = range(1, len(history.history['loss']) + 1)
    
    fig, axes = plt.subplots(1, 3, figsize=(18, 5))
    
    # 1. Loss Plot
    axes[0].plot(epochs, history.history['loss'], 'o-', label='Train Loss', color='#e74c3c')
    axes[0].plot(epochs, history.history['val_loss'], 's-', label='Val Loss', color='#c0392b')
    axes[0].set_title('Historial de Pérdida (Loss)', fontsize=12, fontweight='bold')
    axes[0].set_xlabel('Epochs')
    axes[0].set_ylabel('Loss')
    axes[0].grid(True, linestyle='--')
    axes[0].legend()
    
    # 2. Accuracy Plot
    axes[1].plot(epochs, history.history['accuracy'], 'o-', label='Train Acc', color='#3498db')
    axes[1].plot(epochs, history.history['val_accuracy'], 's-', label='Val Acc', color='#2980b9')
    axes[1].set_title('Historial de Exactitud (Accuracy)', fontsize=12, fontweight='bold')
    axes[1].set_xlabel('Epochs')
    axes[1].set_ylabel('Accuracy')
    axes[1].grid(True, linestyle='--')
    axes[1].legend()
    
    # 3. Recall Plot
    axes[2].plot(epochs, history.history['recall'], 'o-', label='Train Recall', color='#2ecc71')
    axes[2].plot(epochs, history.history['val_recall'], 's-', label='Val Recall', color='#27ae60')
    axes[2].set_title('Historial de Sensibilidad (Recall)', fontsize=12, fontweight='bold')
    axes[2].set_xlabel('Epochs')
    axes[2].set_ylabel('Recall')
    axes[2].grid(True, linestyle='--')
    axes[2].legend()
    
    plt.tight_layout()
    plt.savefig(output_path, dpi=300)
    plt.close()
    print(f"[OK] Gráfica de entrenamiento guardada en: {os.path.abspath(output_path)}")

def plot_confusion_matrix(y_true, y_pred, output_path="ia/confusion_matrix.png"):
    """
    Computes and saves a beautifully formatted confusion matrix using Seaborn.
    """
    cm = confusion_matrix(y_true, y_pred)
    
    plt.figure(figsize=(6, 5))
    sns.heatmap(
        cm, 
        annot=True, 
        fmt='d', 
        cmap='Blues', 
        xticklabels=['Normal (0)', 'Retinopatía (1)'],
        yticklabels=['Normal (0)', 'Retinopatía (1)'],
        cbar=False,
        annot_kws={"size": 14, "weight": "bold"}
    )
    
    plt.title('Matriz de Confusión (Tamizaje Preliminar)', fontsize=12, fontweight='bold', pad=15)
    plt.ylabel('Clase Real (Médico)', fontsize=10, fontweight='bold')
    plt.xlabel('Clase Predicha (Modelo)', fontsize=10, fontweight='bold')
    plt.tight_layout()
    plt.savefig(output_path, dpi=300)
    plt.close()
    print(f"[OK] Matriz de Confusión guardada en: {os.path.abspath(output_path)}")

def train_and_evaluate(epochs=15, batch_size=32):
    """
    Loads pipelines, compiles the model, runs the training loop,
    monitors high Recall, and evaluates the final performance.
    """
    print("=" * 60)
    print(" ENTRENAMIENTO Y EVALUACIÓN DEL MODELO TESE DR")
    print("=" * 60)
    
    # 1. Load data pipelines
    train_ds, val_ds = get_dataset_pipelines(batch_size=batch_size)
    
    # 2. Build the model
    model = build_model()
    
    # Compile the model
    # Prioritizing RECALL (Sensitivity) to reduce false negatives
    model.compile(
        optimizer=tf.keras.optimizers.Adam(learning_rate=1e-4),
        loss='binary_crossentropy',
        metrics=[
            'accuracy', 
            tf.keras.metrics.Recall(name='recall'),
            tf.keras.metrics.Precision(name='precision')
        ]
    )
    
    print("\nResumen del Modelo:")
    model.summary()
    
    # 3. Callbacks for robust training
    checkpoint_path = "ia/best_model.h5"
    
    callbacks = [
        # Save best model focusing on validation recall & loss balanced
        tf.keras.callbacks.ModelCheckpoint(
            checkpoint_path,
            monitor='val_recall', # Save based on maximizing Sensitivity
            save_best_only=True,
            mode='max',
            verbose=1
        ),
        # Early Stopping to avoid overfitting if val loss does not improve for 4 epochs
        tf.keras.callbacks.EarlyStopping(
            monitor='val_loss',
            patience=4,
            restore_best_weights=True,
            verbose=1
        ),
        # Learning rate decay if training plateaus
        tf.keras.callbacks.ReduceLROnPlateau(
            monitor='val_loss',
            factor=0.2,
            patience=2,
            min_lr=1e-6,
            verbose=1
        )
    ]
    
    # 4. Training loop
    print(f"\nIniciando entrenamiento por {epochs} épocas...")
    history = model.fit(
        train_ds,
        validation_data=val_ds,
        epochs=epochs,
        callbacks=callbacks
    )
    
    # 5. Load the best saved model for evaluation
    print(f"\n[i] Cargando el mejor modelo guardado desde: {checkpoint_path}")
    best_model = tf.keras.models.load_model(checkpoint_path)
    
    # Save the architecture as native keras for conversion safety
    best_model.save("ia/best_model.keras")
    
    # 6. Evaluation and metrics generation
    print("\n[5/5] Realizando predicciones sobre el set de validación...")
    
    # Extract actual labels and predict
    all_labels = []
    all_preds = []
    
    for images, labels in val_ds:
        preds = best_model.predict(images, verbose=0)
        all_labels.extend(labels.numpy())
        # Predict 1 (RD) if probability is >= 0.5
        all_preds.extend((preds > 0.5).astype(int).flatten())
        
    y_true = np.array(all_labels)
    y_pred = np.array(all_preds)
    
    # Plots
    plot_training_history(history)
    plot_confusion_matrix(y_true, y_pred)
    
    # Classification Report
    print("\n" + "=" * 60)
    print(" INFORME DE CLASIFICACIÓN (MÉTRICAS MÉDICAS)")
    print("=" * 60)
    report = classification_report(
        y_true, 
        y_pred, 
        target_names=['Normal (Sano)', 'RD (Características compatibles)']
    )
    print(report)
    
    # Calculate exact Recall for Class 1 (RD)
    tn, fp, fn, tp = confusion_matrix(y_true, y_pred).ravel()
    sensibilidad = tp / (tp + fn)
    especificidad = tn / (tn + fp)
    
    print("-" * 60)
    print(f"  SENSIBILIDAD (RECALL - EVITA FALSOS NEGATIVOS): {sensibilidad * 100:.2f}%")
    print(f"  ESPECIFICIDAD (EVITA FALSOS POSITIVOS):         {especificidad * 100:.2f}%")
    print("=" * 60)
    print("\n¡El Paso 3 ha finalizado con éxito!")

if __name__ == "__main__":
    train_and_evaluate(epochs=15)
