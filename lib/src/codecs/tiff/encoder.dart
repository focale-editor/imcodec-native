part of '../tiff.dart';

/// Encodes TIFF through libtiff using Imcodec's options.
final class NativeTiffEncoder extends NativeRasterEncoder<TiffEncodeOptions> {
  /// Use Adobe Deflate compression for sample writes instead of PackBits.
  final bool deflateSamples;

  /// Creates a native TIFF encoder with a bounded output allocation.
  const NativeTiffEncoder({super.maxOutputBytes, this.deflateSamples = false}) : super(defaultEncodeOptions: const TiffEncodeOptions());

  @override
  NativeRequest createRequest(Image image, TiffEncodeOptions options) => NativeRequest(
    operation: NativeOperation.encode,
    format: 8,
    bytes: image.bytes,
    width: image.width,
    height: image.height,
    speed: options.compression == TiffCompression.packBits ? 1 : 0,
    maxOutputBytes: maxOutputBytes,
  );

  @override
  NativeRequest createSampleRequest(DecodedImage image, TiffEncodeOptions options) {
    if (options.byteOrder != Endian.little || options.photoshopData != null) {
      throw UnsupportedError('Native TIFF samples require little-endian, flat output');
    }
    if (image.iccProfile != null && options.iccProfile != null) {
      throw ArgumentError('Supply only one TIFF profile');
    }
    return NativeRequest(
      operation: NativeOperation.encodeSamples,
      format: 8,
      bytes: Uint8List(0),
      speed: deflateSamples
          ? 2
          : options.compression == TiffCompression.packBits
          ? 1
          : 0,
      maxOutputBytes: maxOutputBytes,
    ).withSamples(image);
  }

  /// Adds requested density and ICC data without changing encoded pixel strips.
  @override
  Uint8List finishEncoding(Uint8List encoded, TiffEncodeOptions options) =>
      tiffWithMetadata(encoded, pixelsPerInch: options.pixelsPerInch, iccProfile: options.iccProfile, maxOutputBytes: maxOutputBytes);
}
