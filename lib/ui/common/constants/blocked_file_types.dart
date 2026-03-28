/// File extensions blocked from scanning, sharing, and cloud upload.
///
/// Google Play policy prohibits apps that facilitate installation of apps
/// from unknown sources (Device and Network Abuse policy). Additionally,
/// Android Developer Verification (Sept 2026) restricts sideloading.
class BlockedFileTypes {
  BlockedFileTypes._();

  static const Set<String> extensions = {
    'apk', // Android Package
    'xapk', // Compressed APK bundle
    'aab', // Android App Bundle
    'ipa', // iOS App Archive
    'appx', // Windows App Package
    'msix', // Windows App Package
  };

  static const Set<String> mimeTypes = {
    'application/vnd.android.package-archive',
    'application/x-authorware-bin',
  };

  /// Returns true if the file extension is blocked by policy.
  static bool isBlocked(String filePath) {
    final ext = filePath.split('.').last.toLowerCase();
    return extensions.contains(ext);
  }

  /// Returns true if the MIME type is blocked by policy.
  static bool isMimeBlocked(String mimeType) {
    return mimeTypes.contains(mimeType.toLowerCase());
  }

  /// User-facing message explaining why the file type is blocked.
  static const String userMessage =
      'App package files cannot be shared. This is required by store policy.';
}
