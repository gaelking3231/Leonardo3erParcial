import tensorflow as tf
import os

def convert_model():
    print("============================================================")
    print(" CONVERSIÓN Y CUANTIZACIÓN A TENSORFLOW LITE (TFLITE)       ")
    print("============================================================")
    
    # Buscar el mejor modelo
    model_path = 'ia/best_model.keras'
    if not os.path.exists(model_path):
        model_path = 'ia/best_model.h5'
        
    if not os.path.exists(model_path):
        print(f"[X] Error: No se encontró el modelo entrenado en 'ia/best_model.keras' o 'ia/best_model.h5'.")
        return
        
    print(f"[...] Cargando el modelo Keras desde '{model_path}'...")
    model = tf.keras.models.load_model(model_path)
    
    print("[...] Iniciando conversión a TFLite con Dynamic Range Quantization...")
    converter = tf.lite.TFLiteConverter.from_keras_model(model)
    converter.optimizations = [tf.lite.Optimize.DEFAULT]
    
    tflite_model = converter.convert()
    
    # Asegurarnos de que el directorio de salida exista
    os.makedirs('ia', exist_ok=True)
    tflite_output_path = 'ia/model.tflite'
    
    print(f"[...] Guardando el modelo cuantizado en '{tflite_output_path}'...")
    with open(tflite_output_path, 'wb') as f:
        f.write(tflite_model)
        
    # Validar tamaño del archivo
    size_mb = os.path.getsize(tflite_output_path) / (1024 * 1024)
    print(f"[OK] Modelo convertido exitosamente a TFLite.")
    print(f"     -> Tamaño final: {size_mb:.2f} MB")
    
    if size_mb < 15.0:
        print(f"     -> [OK] El modelo cumple con la restricción de peso de TESE (< 15 MB).")
    else:
        print(f"     -> [WARNING] El modelo supera los 15 MB ({size_mb:.2f} MB).")
        
    print("============================================================")

if __name__ == '__main__':
    convert_model()
