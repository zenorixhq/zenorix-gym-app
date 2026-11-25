class GymSyncPlatform {
  static void init(void Function(String) onMessage) {
    // No-op on native platforms
  }

  static void postMessage(String message) {
    // No-op on native platforms
  }
}
