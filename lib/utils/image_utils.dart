import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;

/// Collection of helpers for decoding, resizing, and normalizing images.
class ImageUtils {
  const ImageUtils._();

  /// Loads an asset file into memory as bytes.
  static Future<Uint8List> loadAssetBytes(String assetPath) async {
    final data = await rootBundle.load(assetPath);
    return data.buffer.asUint8List();
  }

  /// Decodes raw bytes into an [img.Image].
  static img.Image? decodeImage(Uint8List bytes) => img.decodeImage(bytes);

  /// Converts a [CameraImage] in YUV420 format to an RGB [img.Image].
  static img.Image convertCameraImage(CameraImage cameraImage) {
    final width = cameraImage.width;
    final height = cameraImage.height;
    final converted = img.Image(width: width, height: height);

    final yPlane = cameraImage.planes[0];
    final uPlane = cameraImage.planes[1];
    final vPlane = cameraImage.planes[2];

    final uvRowStride = uPlane.bytesPerRow;
    final uvPixelStride = uPlane.bytesPerPixel ?? 1;

    for (var y = 0; y < height; y++) {
      final uvRow = (y >> 1) * uvRowStride;
      for (var x = 0; x < width; x++) {
        final uvIndex = uvRow + (x >> 1) * uvPixelStride;
        final yValue = yPlane.bytes[y * yPlane.bytesPerRow + x];
        final uValue = uPlane.bytes[uvIndex];
        final vValue = vPlane.bytes[uvIndex];

        final rgb = _yuvToRgb(yValue, uValue, vValue);
        converted.setPixelRgba(x, y, rgb[0], rgb[1], rgb[2], 255);
      }
    }

    return converted;
  }

  /// Resizes [image] to [size] x [size] and converts it into a normalized tensor.
  static List<List<List<List<double>>>> imageToInputTensor(
    img.Image image,
    int size,
  ) {
    final resized = img.copyResize(
      image,
      width: size,
      height: size,
      interpolation: img.Interpolation.linear,
    );

    final tensor = List.generate(
      1,
      (_) => List.generate(
        size,
        (_) => List.generate(
          size,
          (_) => List.filled(3, 0.0),
        ),
      ),
    );

    for (var y = 0; y < size; y++) {
      for (var x = 0; x < size; x++) {
        final pixel = resized.getPixel(x, y);
        tensor[0][y][x][0] = pixel.r / 255.0;
        tensor[0][y][x][1] = pixel.g / 255.0;
        tensor[0][y][x][2] = pixel.b / 255.0;
      }
    }

    return tensor;
  }

  static List<int> _yuvToRgb(int y, int u, int v) {
    final yValue = y.toDouble();
    final uValue = u.toDouble() - 128.0;
    final vValue = v.toDouble() - 128.0;

    var r = yValue + 1.370705 * vValue;
    var g = yValue - 0.337633 * uValue - 0.698001 * vValue;
    var b = yValue + 1.732446 * uValue;

    r = r.clamp(0, 255);
    g = g.clamp(0, 255);
    b = b.clamp(0, 255);

    return [r.toInt(), g.toInt(), b.toInt()];
  }
}



