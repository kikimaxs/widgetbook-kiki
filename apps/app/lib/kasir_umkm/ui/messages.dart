import '../core/api/api_exception.dart';
import '../core/l10n/strings.dart';

String errorMessage(Object error) {
  if (error is! ApiException) return S.t('common.unknownError');
  if (error.isNetwork) return S.t('common.networkError');
  if (error.isServerSide) return S.t('common.serverError');
  if (error.code == 'RATE_LIMITED') return S.t('auth.login.rateLimited');
  if (error.code == 'FORBIDDEN') return S.t('common.accessDenied.body');
  return S.t('common.unknownError');
}

String? errorRef(Object error) =>
    error is ApiException && error.requestId != null ? S.t('common.errorRef', {'code': error.requestId}) : null;

String? sessionReasonText(String? code) => switch (code) {
      'SESSION_EXPIRED' => S.t('auth.reason.sessionExpired'),
      'SESSION_INVALID' => S.t('auth.reason.sessionInvalid'),
      'PASSWORD_CHANGED' => S.t('auth.reason.passwordChanged'),
      'REVOKED_BY_OWNER' => S.t('auth.reason.revoked'),
      'TOKEN_REUSE' => S.t('auth.reason.tokenReuse'),
      'SERVER_RESTORE' => S.t('auth.reason.serverRestore'),
      _ => null,
    };
