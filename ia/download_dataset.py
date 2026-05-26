import os
import zipfile
import shutil
import pandas as pd
from sklearn.model_selection import train_test_split

def setup_kaggle_credentials():
    """
    Guides the user to configure Kaggle API credentials.
    Supports both the legacy kaggle.json and the new Kaggle API token (access_token).
    """
    kaggle_dir = os.path.expanduser('~/.kaggle')
    kaggle_json_dest = os.path.join(kaggle_dir, 'kaggle.json')
    access_token_dest = os.path.join(kaggle_dir, 'access_token')
    
    local_kaggle_json = 'kaggle.json'
    local_access_token = 'access_token'

    print("=" * 60)
    print(" CONFIGURACIÓN DE CREDENCIALES DE KAGGLE API")
    print("=" * 60)

    # 1. Check if new access_token already exists
    if os.path.exists(access_token_dest):
        print(f"[✔] Token de Kaggle (access_token) detectado en: {access_token_dest}")
        return True

    # 2. Check if legacy kaggle.json already exists
    if os.path.exists(kaggle_json_dest):
        print(f"[✔] Credenciales legacy (kaggle.json) detectadas en: {kaggle_json_dest}")
        return True

    # 3. Check if local access_token exists
    if os.path.exists(local_access_token):
        print(f"[i] Detectado 'access_token' local. Copiando a {access_token_dest}...")
        os.makedirs(kaggle_dir, exist_ok=True)
        shutil.copy(local_access_token, access_token_dest)
        if os.name != 'nt':
            os.chmod(access_token_dest, 0o600)
        print("[✔] Token de Kaggle configurado correctamente.")
        return True

    # 4. Check if local kaggle.json exists
    if os.path.exists(local_kaggle_json):
        print(f"[i] Detectado 'kaggle.json' local. Copiando a {kaggle_json_dest}...")
        os.makedirs(kaggle_dir, exist_ok=True)
        shutil.copy(local_kaggle_json, kaggle_json_dest)
        if os.name != 'nt':
            os.chmod(kaggle_json_dest, 0o600)
        print("[✔] Credenciales legacy configuradas correctamente.")
        return True

    # 5. Interactive input of the new token
    print("\n[!] No se encontraron credenciales de Kaggle (kaggle.json o access_token).")
    print("Veo que tienes abierto el navegador con el nuevo Token de Kaggle (KGAT_...).")
    user_token = input("\nPor favor, pega tu Token de Kaggle (el texto largo que empieza con 'KGAT_'): ").strip()
    
    if user_token.startswith("KGAT_"):
        try:
            os.makedirs(kaggle_dir, exist_ok=True)
            with open(access_token_dest, 'w', encoding='utf-8') as f:
                f.write(user_token)
            if os.name != 'nt':
                os.chmod(access_token_dest, 0o600)
            print(f"\n[✔] Se ha creado y configurado tu token en: {access_token_dest}")
            return True
        except Exception as e:
            print(f"[X] Error al escribir el archivo de token: {e}")
            return False
    else:
        print("\n[X] El token ingresado no es válido (debe comenzar con 'KGAT_').")
        print("También puedes descargar el archivo 'kaggle.json' si haces scroll hacia abajo")
        print("en esa misma página de Kaggle, bajo la sección 'Legacy API Credentials'.")
        print("=" * 60)
        return False


def download_and_extract():
    """
    Downloads and extracts the APTOS 2019 Blindness Detection dataset using Kaggle API.
    """
    dataset_name = "aptos2019-blindness-detection"
    raw_dir = "dataset/raw"
    
    print(f"\n[1/4] Iniciando descarga del dataset '{dataset_name}'...")
    os.makedirs(raw_dir, exist_ok=True)

    # Import kaggle inside to avoid error if not installed yet
    try:
        from kaggle.api.kaggle_api_extended import KaggleApi
        api = KaggleApi()
        api.authenticate()
    except Exception as e:
        print(f"[X] Error de autenticación con Kaggle: {e}")
        print("Asegúrate de que 'kaggle.json' tiene las credenciales correctas.")
        return False

    zip_path = os.path.join(raw_dir, f"{dataset_name}.zip")
    
    # Download dataset
    if not os.path.exists(zip_path) and not os.path.exists(os.path.join(raw_dir, "train.csv")):
        try:
            print("[...] Descargando archivos (esto puede tardar varios minutos, pesa ~9.5 GB)...")
            api.competition_download_files(dataset_name, path=raw_dir, quiet=False)
            print("[✔] Descarga completada.")
        except Exception as e:
            print(f"[X] Falló la descarga: {e}")
            return False
    else:
        print("[✔] El dataset ya está descargado o parcialmente extraído.")

    # Extracting ZIP
    if os.path.exists(zip_path):
        print("\n[2/4] Descomprimiendo dataset...")
        try:
            with zipfile.ZipFile(zip_path, 'r') as zip_ref:
                zip_ref.extractall(raw_dir)
            print("[✔] Extracción completada.")
            # Remove zip file to save space
            os.remove(zip_path)
            print("[i] Archivo ZIP eliminado para ahorrar espacio en disco.")
        except Exception as e:
            print(f"[X] Error al descomprimir: {e}")
            return False
    else:
        print("[✔] Los archivos ya se encuentran descomprimidos.")
    
    return True

def build_binary_dataset():
    """
    Reads the metadata, maps labels to binary (0: Normal, 1: RD),
    splits into Train (80%) and Validation (20%) sets,
    and structures the dataset in subdirectories.
    """
    raw_dir = "dataset/raw"
    output_dir = "dataset/processed"
    csv_path = os.path.join(raw_dir, "train.csv")
    images_dir = os.path.join(raw_dir, "train_images")

    if not os.path.exists(csv_path):
        print(f"[X] Error: No se encontró {csv_path}. Verifica que la descarga se completó.")
        return

    print("\n[3/4] Procesando metadatos y mapeo binario...")
    df = pd.read_csv(csv_path)
    
    # Map classes: 0 -> 0 (Normal), 1,2,3,4 -> 1 (Retinopatía Diabética)
    df['binary_diagnosis'] = df['diagnosis'].apply(lambda x: 0 if x == 0 else 1)

    print("\nDistribución original de clases:")
    print(df['diagnosis'].value_counts().sort_index())
    
    print("\nDistribución binaria resultante:")
    dist = df['binary_diagnosis'].value_counts()
    print(f"  Clase 0 (Sano / Sin hallazgos): {dist[0]} imágenes")
    print(f"  Clase 1 (Compatible con RD):    {dist[1]} imágenes")
    
    # Train / Val Split (80% Train, 20% Validation)
    train_df, val_df = train_test_split(
        df, 
        test_size=0.20, 
        random_state=42, 
        stratify=df['binary_diagnosis']
    )
    
    print(f"\nDivisión del dataset (80% Train, 20% Validation):")
    print(f"  Entrenamiento (Train): {len(train_df)} imágenes")
    print(f"  Validación (Val):      {len(val_df)} imágenes")

    # Destination directories
    splits = {
        'train': train_df,
        'val': val_df
    }
    
    classes = {
        0: '0_normal',
        1: '1_rd'
    }

    print("\n[4/4] Organizando imágenes en subcarpetas estructuradas...")
    
    for split_name, split_df in splits.items():
        for class_val, class_name in classes.items():
            path = os.path.join(output_dir, split_name, class_name)
            os.makedirs(path, exist_ok=True)

        count = 0
        total = len(split_df)
        for idx, row in split_df.iterrows():
            img_name = f"{row['id_code']}.png"
            src_path = os.path.join(images_dir, img_name)
            
            # Destination path based on split and class
            dest_folder = os.path.join(output_dir, split_name, classes[row['binary_diagnosis']])
            dest_path = os.path.join(dest_folder, img_name)

            if os.path.exists(src_path):
                # Copying image
                shutil.copy(src_path, dest_path)
                count += 1
            else:
                # Some images might be missing or extension could be different (safety fallback)
                print(f"[!] Archivo no encontrado: {src_path}")
            
            if count % 200 == 0:
                print(f"  [{split_name.upper()}] Copiadas {count}/{total} imágenes...")
                
        print(f"[✔] Split {split_name.upper()} finalizado. Total copiado: {count} imágenes.")

    print("\n" + "=" * 60)
    print(" PROCESAMIENTO COMPLETADO EXITOSAMENTE")
    print("=" * 60)
    print(f"Tu dataset binario está listo en: {os.path.abspath(output_dir)}")
    print("Estructura generada:")
    print("  dataset/processed/")
    print("    ├── train/")
    print("    │    ├── 0_normal/   <-- Imágenes de pacientes sin RD")
    print("    │    └── 1_rd/       <-- Imágenes con características de RD")
    print("    └── val/")
    print("         ├── 0_normal/   <-- Imágenes de validación")
    print("         └── 1_rd/       <-- Imágenes de validación")
    print("=" * 60)

if __name__ == "__main__":
    if setup_kaggle_credentials():
        if download_and_extract():
            build_binary_dataset()
        else:
            print("\n[X] La descarga o extracción falló. Revisa los mensajes anteriores.")
    else:
        print("\n[i] Ejecuta nuevamente el script una vez que hayas colocado 'kaggle.json' en la carpeta.")
