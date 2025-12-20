class TLEParser {
  static bool parseTLE(String line1, String line2) {
    try {
      if (line1.startsWith('1 ') && line2.startsWith('2 ')) {
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}
