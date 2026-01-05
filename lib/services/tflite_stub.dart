// Stub for TFLite on Web (where dart:ffi is not available)
// This allows the code to compile on Web, falling back to the mock logic.

class Interpreter {
  static Future<Interpreter> fromAsset(String path) async {
    throw UnsupportedError("TFLite not supported on Web");
  }

  void run(Object input, Object output) {
    throw UnsupportedError("TFLite not supported on Web");
  }

  void close() {}
}
