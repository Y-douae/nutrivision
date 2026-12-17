"""Prépare un modèle TFLite pour l'application : python tools/prepare_model.py

Lit nutrivision.tflite (export de l'entraînement), fixe le lot à 1 image et
écrit assets/models/nutrivision.tflite. Les poids ne changent pas. Sans cela,
le navigateur refuse le modèle ("requires fully static tensor shapes").
Nécessite : pip install tensorflow
"""
import numpy as np
import tensorflow as tf
from tensorflow.lite.tools import flatbuffer_utils

SOURCE = "nutrivision.tflite"
TARGET = "assets/models/nutrivision.tflite"


def predict(path, image):
    model = tf.lite.Interpreter(model_path=path)
    model.allocate_tensors()
    model.set_tensor(model.get_input_details()[0]["index"], image)
    model.invoke()
    return model.get_tensor(model.get_output_details()[0]["index"])


model = flatbuffer_utils.read_model(SOURCE)
for graph in model.subgraphs:
    for tensor in graph.tensors:
        tensor.shapeSignature = None  # garde "shape", où le lot vaut déjà 1
flatbuffer_utils.write_model(model, TARGET)

# Contrôle : les deux modèles doivent donner exactement le même résultat.
rng = np.random.default_rng(0)
for _ in range(5):
    image = rng.uniform(0, 255, (1, 224, 224, 3)).astype(np.float32)
    assert np.allclose(predict(SOURCE, image), predict(TARGET, image), atol=1e-6)
print("Modèle prêt :", TARGET)
