import '../l10n/generated/app_localizations.dart';

class ApiException implements Exception {
  const ApiException(this.code, {this.status, this.details});

  final String code;
  final int? status;
  final Map<String, dynamic>? details;
}

String apiErrorText(AppLocalizations l10n, Object error) {
  if (error is ApiException) {
    return switch (error.code) {
      'ACCOUNT_PENDING' => l10n.errorAccountPending,
      'ACCOUNT_DISABLED' => l10n.errorAccountDisabled,
      'INVALID_CREDENTIALS' => l10n.errorInvalidCredentials,
      'EMAIL_TAKEN' => l10n.errorEmailTaken,
      'EMAIL_REQUIRED' => l10n.errorEmailRequired,
      'SOCIAL_UNAVAILABLE' => l10n.errorSocialUnavailable,
      'PHONE_TAKEN' => l10n.errorPhoneTaken,
      'INVALID_LOCATION' => l10n.errorInvalidLocation,
      'VALIDATION_ERROR' => l10n.errorValidation,
      'RATE_LIMITED' => l10n.errorRateLimited,
      'NETWORK' => l10n.errorNetwork,
      'SLOT_TAKEN' => l10n.slotTaken,
      'CANCEL_TOO_LATE' => l10n.cancelTooLate,
      'NOT_CANCELLABLE' => l10n.notCancellable,
      'IN_USE' => l10n.errorInUse,
      'ACCOUNT_IN_USE' => l10n.errorAccountInUse,
      'ALREADY_ACCEPTED' => l10n.errorAlreadyAccepted,
      'FORBIDDEN' => l10n.errorForbidden,
      'FILE_TOO_LARGE' || 'PAYLOAD_TOO_LARGE' => l10n.errorFileTooLarge,
      'FILE_TYPE_NOT_ALLOWED' => l10n.errorFileType,
      _ => l10n.errorGeneric,
    };
  }
  return l10n.errorGeneric;
}
