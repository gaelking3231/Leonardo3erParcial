# 👁️ Sistema de Tamizaje de Retinopatía Diabética con IA (TESE - 3er Parcial)

Este proyecto consiste en un sistema integral de tamizaje para la detección temprana de **Retinopatía Diabética (RD)** a partir de imágenes de fondo de ojo. El sistema consta de un modelo de Inteligencia Artificial (Red Neuronal Convolucional) entrenado con TensorFlow/Keras y convertido a TensorFlow Lite para ejecutarse de manera local y offline dentro de una aplicación móvil moderna desarrollada en Flutter.

Proyecto realizado como parte del examen/evaluación del **Tercer Parcial** en el **Tecnológico de Estudios Superiores de Ecatepec (TESE)**.

---

## 🚀 Características Principales

*   **Entrenamiento y Preprocesamiento Avanzado (`ia/`)**:
    *   Preprocesamiento basado en el filtro de **Ben Graham** (sustracción de color local y ajuste de contraste) para resaltar las microaneurismas y hemorragias características de la retinopatía.
    *   Entrenamiento de una Red Neuronal Convolucional (CNN) optimizada.
    *   Métricas de rendimiento: Generación automática de curvas de entrenamiento y matriz de confusión.
    *   Conversión automatizada del modelo entrenado a formato **TensorFlow Lite (`.tflite`)** de 2.8 MB para ejecución en móviles.
*   **Aplicación Móvil Premium (`app/`)**:
    *   Desarrollada en **Flutter** para máximo rendimiento nativo.
    *   Interfaz con diseño **Aesthetic Moderno** (colores neón cian/azul, modo oscuro premium, degradados elegantes y elementos visuales interactivos).
    *   Efecto de escáner láser de neón animado durante el análisis.
    *   **Inferencia local y 100% offline**: el modelo corre directamente en el dispositivo móvil sin depender de internet o servidores externos (ideal para zonas rurales).
    *   Pantalla detallada de resultados con porcentaje de confianza de la predicción y un aviso ético y legal de descargo de responsabilidad médica.

---

## 📁 Estructura del Repositorio

```text
Leonardo3erParcial/
│
├── app/                  # Código fuente de la aplicación móvil en Flutter
│   ├── assets/           # Archivos estáticos y el modelo TensorFlow Lite (model.tflite)
│   ├── lib/              # Código Dart (arquitectura limpia: screens, services, theme)
│   └── pubspec.yaml      # Dependencias de Flutter (tflite_flutter, image_picker, etc.)
│
├── ia/                   # Scripts de Python para Inteligencia Artificial
│   ├── train.py          # Entrenamiento de la red neuronal convolucional
│   ├── preprocess.py     # Aplicación del filtro Ben Graham y preparación del dataset
│   ├── convert_tflite.py # Conversión del modelo .h5/.keras a formato .tflite
│   ├── download_dataset.py # Descarga automatizada de imágenes de retinopatía
│   └── requirements.txt  # Librerías de Python requeridas (tensorflow, opencv, etc.)
│
└── .gitignore            # Archivos excluidos del control de versiones (datasets, temporales)
```

---

## 🛠️ Instrucciones de Configuración y Uso

### 🧠 1. Inteligencia Artificial (Entrenamiento y Conversión)

Para ejecutar los scripts de entrenamiento y preprocesamiento en la carpeta `ia/`:

1.  Asegúrate de tener instalado Python 3.9 o superior.
2.  Instala las dependencias necesarias:
    ```bash
    cd ia
    pip install -r requirements.txt
    ```
3.  Descarga el dataset (si no lo tienes localmente):
    ```bash
    python download_dataset.py
    ```
4.  Entrena el modelo y genera las gráficas:
    ```bash
    python train.py
    ```
5.  Convierte el modelo entrenado a TensorFlow Lite:
    ```bash
    python convert_tflite.py
    ```

### 📱 2. Aplicación Móvil en Flutter

Para correr la aplicación móvil:

1.  Instala el SDK de Flutter (versión estable recomendada).
2.  Configura las dependencias del proyecto:
    ```bash
    cd app
    flutter pub get
    ```
3.  Asegúrate de tener conectado un emulador o un dispositivo físico Android/iOS con la depuración USB activada.
4.  Ejecuta la aplicación en modo desarrollo:
    ```bash
    flutter run
    ```

---

## 📊 Métricas del Modelo y Validación Social

El modelo cuenta con una alta sensibilidad (94.09%) para evitar falsos negativos en diagnósticos médicos.
*   **Sensibilidad (Recall)**: 94.09% - Priorizado para no omitir ningún paciente sospechoso de retinopatía.
*   **Fidelidad de Inferencia**: El análisis se ejecuta localmente mediante la librería `tflite_flutter` optimizada con delegados nativos de CPU.
*   **Enfoque Social**: El sistema está pensado como una herramienta de tamizaje de bajo costo en clínicas rurales de atención primaria para agilizar la detección y canalización urgente de pacientes con el especialista (Oftalmólogo).
