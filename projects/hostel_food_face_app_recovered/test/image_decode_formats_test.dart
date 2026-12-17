import 'dart:typed_data';

import 'package:camera/camera.dart';
// ignore: depend_on_referenced_packages
import 'package:camera_platform_interface/camera_platform_interface.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hostel_food_face_app/services/face_quality_and_liveness.dart';
import 'package:image/image.dart' as img;
// ignore: depend_on_referenced_packages
import 'package:opencv_dart/opencv_dart.dart' as cv;

void main() {
  img.Image makeSampleRgb({int width = 64, int height = 48}) {
    final im = img.Image(width: width, height: height);
    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        im.setPixelRgb(x, y, 200, 100, 40);
      }
    }
    return im;
  }

  void expectCanonicalPngDecodesWithOpenCv(
    CanonicalFrame? frame,
    int expectedW,
    int expectedH,
  ) {
    expect(frame, isNotNull);
    expect(frame!.canonicalBytes.isNotEmpty, isTrue);
    expect(
      frame.canonicalBytes.take(4).toList(),
      equals([0x89, 0x50, 0x4E, 0x47]),
      reason:
          'canonicalBytes must use PNG so OpenCV cv.imdecode decodes reliably on all platforms',
    );
    expect(frame.uprightRgb.width, expectedW);
    expect(frame.uprightRgb.height, expectedH);
    expect(frame.uprightRgb.numChannels, 3);

    final mat = cv.imdecode(frame.canonicalBytes, cv.IMREAD_COLOR);
    try {
      expect(mat.isEmpty, isFalse);
      expect(mat.cols, expectedW);
      expect(mat.rows, expectedH);
    } finally {
      mat.dispose();
    }
  }

  test('Empty and corrupt image bytes return null safely without throwing', () {
    expect(FacePreprocessor.canonicalizeImageBytes(Uint8List(0)), isNull);
    expect(
      FacePreprocessor.canonicalizeImageBytes(
        Uint8List.fromList([0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]),
      ),
      isNull,
    );
    expect(
      FacePreprocessor.canonicalizeImageBytes(
        Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 0x00]),
      ),
      isNull,
    );
  });

  test(
    'Raw BMP bytes fail OpenCV cv.imdecode directly, while canonicalizeImageBytes converts JPEG/PNG/BMP/RGBA to decodable PNG',
    () {
      final sample = makeSampleRgb();

      final bmpBytes = Uint8List.fromList(img.encodeBmp(sample));
      final rawBmpMat = cv.imdecode(bmpBytes, cv.IMREAD_COLOR);
      try {
        expect(rawBmpMat.isEmpty, isTrue);
      } finally {
        rawBmpMat.dispose();
      }

      final jpgBytes = Uint8List.fromList(img.encodeJpg(sample, quality: 92));
      final pngBytes = Uint8List.fromList(img.encodePng(sample));

      final rgbaImg = img.Image(width: 64, height: 48, numChannels: 4);
      for (int y = 0; y < 48; y++) {
        for (int x = 0; x < 64; x++) {
          rgbaImg.setPixelRgba(x, y, 200, 100, 40, 255);
        }
      }
      final rgbaPngBytes = Uint8List.fromList(img.encodePng(rgbaImg));

      for (final bytes in [jpgBytes, pngBytes, bmpBytes, rgbaPngBytes]) {
        final canonical = FacePreprocessor.canonicalizeImageBytes(bytes);
        expectCanonicalPngDecodesWithOpenCv(canonical, 64, 48);
      }
    },
  );

  test(
    'canonicalizeCameraImage handles BGRA8888, RGBA, YUV420, NV21, JPEG, and rejects empty/truncated planes',
    () {
      const w = 16;
      const h = 16;

      // 1. Single-plane BGRA8888 (camera_desktop 2.x on Windows / iOS BGRA)
      final bgraBytes = Uint8List(w * h * 4);
      for (int i = 0; i < w * h; i++) {
        bgraBytes[i * 4 + 0] = 40; // B
        bgraBytes[i * 4 + 1] = 100; // G
        bgraBytes[i * 4 + 2] = 200; // R
        bgraBytes[i * 4 + 3] = 255; // A
      }
      final bgraCam = CameraImage.fromPlatformInterface(
        CameraImageData(
          format: const CameraImageFormat(
            ImageFormatGroup.bgra8888,
            raw: 'BGRA',
          ),
          width: w,
          height: h,
          planes: [
            CameraImagePlane(
              bytes: bgraBytes,
              bytesPerRow: w * 4,
              bytesPerPixel: 4,
              width: w,
              height: h,
            ),
          ],
        ),
      );
      final bgraCanonical = FacePreprocessor.canonicalizeCameraImage(bgraCam);
      expectCanonicalPngDecodesWithOpenCv(bgraCanonical, w, h);
      final bgraPx = bgraCanonical!.uprightRgb.getPixel(0, 0);
      expect(
        [bgraPx.r.toInt(), bgraPx.g.toInt(), bgraPx.b.toInt()],
        equals([200, 100, 40]),
      );

      // 2. Single-plane RGBA (camera_desktop 1.x / RGBA stream)
      final rgbaBytes = Uint8List(w * h * 4);
      for (int i = 0; i < w * h; i++) {
        rgbaBytes[i * 4 + 0] = 200; // R
        rgbaBytes[i * 4 + 1] = 100; // G
        rgbaBytes[i * 4 + 2] = 40; // B
        rgbaBytes[i * 4 + 3] = 255; // A
      }
      final rgbaCam = CameraImage.fromPlatformInterface(
        CameraImageData(
          format: const CameraImageFormat(
            ImageFormatGroup.bgra8888,
            raw: 'RGBA',
          ),
          width: w,
          height: h,
          planes: [
            CameraImagePlane(
              bytes: rgbaBytes,
              bytesPerRow: w * 4,
              bytesPerPixel: 4,
              width: w,
              height: h,
            ),
          ],
        ),
      );
      final rgbaCanonical = FacePreprocessor.canonicalizeCameraImage(rgbaCam);
      expectCanonicalPngDecodesWithOpenCv(rgbaCanonical, w, h);
      final rgbaPx = rgbaCanonical!.uprightRgb.getPixel(0, 0);
      expect(
        [rgbaPx.r.toInt(), rgbaPx.g.toInt(), rgbaPx.b.toInt()],
        equals([200, 100, 40]),
      );

      // 3. YUV420 (Android CameraX 3-plane)
      final yPlane = Uint8List.fromList(List.filled(w * h, 128));
      final uPlane = Uint8List.fromList(List.filled((w ~/ 2) * (h ~/ 2), 128));
      final vPlane = Uint8List.fromList(List.filled((w ~/ 2) * (h ~/ 2), 128));
      final yuvCam = CameraImage.fromPlatformInterface(
        CameraImageData(
          format: const CameraImageFormat(ImageFormatGroup.yuv420, raw: 35),
          width: w,
          height: h,
          planes: [
            CameraImagePlane(bytes: yPlane, bytesPerRow: w, bytesPerPixel: 1),
            CameraImagePlane(
              bytes: uPlane,
              bytesPerRow: w ~/ 2,
              bytesPerPixel: 1,
            ),
            CameraImagePlane(
              bytes: vPlane,
              bytesPerRow: w ~/ 2,
              bytesPerPixel: 1,
            ),
          ],
        ),
      );
      expectCanonicalPngDecodesWithOpenCv(
        FacePreprocessor.canonicalizeCameraImage(yuvCam),
        w,
        h,
      );

      // 4. NV21 (Android 2-plane)
      final vuPlane = Uint8List.fromList(List.filled((w ~/ 2) * h, 128));
      final nv21Cam = CameraImage.fromPlatformInterface(
        CameraImageData(
          format: const CameraImageFormat(ImageFormatGroup.nv21, raw: 17),
          width: w,
          height: h,
          planes: [
            CameraImagePlane(bytes: yPlane, bytesPerRow: w, bytesPerPixel: 1),
            CameraImagePlane(bytes: vuPlane, bytesPerRow: w, bytesPerPixel: 2),
          ],
        ),
      );
      expectCanonicalPngDecodesWithOpenCv(
        FacePreprocessor.canonicalizeCameraImage(nv21Cam),
        w,
        h,
      );

      // 5. JPEG stream frame
      final jpgCam = CameraImage.fromPlatformInterface(
        CameraImageData(
          format: const CameraImageFormat(ImageFormatGroup.jpeg, raw: 256),
          width: w,
          height: h,
          planes: [
            CameraImagePlane(
              bytes: Uint8List.fromList(
                img.encodeJpg(makeSampleRgb(width: w, height: h)),
              ),
              bytesPerRow: w,
            ),
          ],
        ),
      );
      expectCanonicalPngDecodesWithOpenCv(
        FacePreprocessor.canonicalizeCameraImage(jpgCam),
        w,
        h,
      );

      // 6. Empty & truncated camera planes
      final emptyCam = CameraImage.fromPlatformInterface(
        CameraImageData(
          format: const CameraImageFormat(ImageFormatGroup.yuv420, raw: 35),
          width: w,
          height: h,
          planes: [
            CameraImagePlane(
              bytes: Uint8List(0),
              bytesPerRow: w,
              bytesPerPixel: 1,
            ),
            CameraImagePlane(
              bytes: Uint8List(0),
              bytesPerRow: w ~/ 2,
              bytesPerPixel: 1,
            ),
            CameraImagePlane(
              bytes: Uint8List(0),
              bytesPerRow: w ~/ 2,
              bytesPerPixel: 1,
            ),
          ],
        ),
      );
      expect(FacePreprocessor.canonicalizeCameraImage(emptyCam), isNull);

      final truncatedCam = CameraImage.fromPlatformInterface(
        CameraImageData(
          format: const CameraImageFormat(
            ImageFormatGroup.bgra8888,
            raw: 'BGRA',
          ),
          width: w,
          height: h,
          planes: [
            CameraImagePlane(
              bytes: Uint8List(12),
              bytesPerRow: w * 4,
              bytesPerPixel: 4,
            ),
          ],
        ),
      );
      expect(FacePreprocessor.canonicalizeCameraImage(truncatedCam), isNull);
    },
  );
}
