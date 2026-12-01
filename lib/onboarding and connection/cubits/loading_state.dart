enum LoadingStatus { loading, done, failed }

class LoadingState {
  final LoadingStatus status;

  /// Address of the robot on the Wi-Fi (set when [status] is done).
  final String baseUrl;

  /// What went wrong (set when [status] is failed).
  final String error;

  const LoadingState(this.status, {this.baseUrl = '', this.error = ''});
}
