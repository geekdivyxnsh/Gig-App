/// Lifecycle of a one-off form submission (login, save task, ...).
enum SubmissionStatus {
  initial,
  submitting,
  success,
  failure;

  bool get isSubmitting => this == SubmissionStatus.submitting;
}
