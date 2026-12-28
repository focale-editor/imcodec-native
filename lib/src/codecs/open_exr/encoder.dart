part of '../open_exr.dart';

/// Encodes OpenEXR through OpenEXR using Imcodec's options.
final class NativeOpenExrEncoder extends NativeRasterEncoder<OpenExrEncodeOptions> {
  /// Creates a native OpenEXR encoder with a bounded output allocation.
  const NativeOpenExrEncoder({super.maxOutputBytes}) : super(defaultEncodeOptions: const OpenExrEncodeOptions());

  @override
  NativeRequest createSampleRequest(DecodedImage image, OpenExrEncodeOptions options) {
    if (image.sampleFormat != DecodedSampleFormat.float32 || image.iccProfile != null) {
      throw const ImageCodecException('FLOAT OpenEXR requires unprofiled extended sRGB float32 samples');
    }
    return NativeRequest(
      operation: NativeOperation.encodeSamples,
      format: 9,
      bytes: image.bytes,
      speed: options.compression.value,
      maxOutputBytes: maxOutputBytes,
    ).withSamples(image);
  }

  @override
  NativeRequest createRequest(Image image, OpenExrEncodeOptions options) => NativeRequest(
    operation: NativeOperation.encode,
    format: 9,
    bytes: image.bytes,
    width: image.width,
    height: image.height,
    speed: options.compression.value,
    maxOutputBytes: maxOutputBytes,
  );
}
