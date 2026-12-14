import 'dart:io';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';

import 'package:en_denki/data/en_denki_parser.dart';
import 'package:en_denki/data/models.dart';
import 'package:en_denki/logger.dart';
import 'package:talker/talker.dart';
import 'package:talker_dio_logger/talker_dio_logger.dart';

/// マイページ取得時のエラー。[message] はそのまま画面に表示できる文言。
sealed class EnDenkiException implements Exception {
  const new(this.message);
  final String message;

  @override
  String toString() => message;
}

/// お客様ID またはパスワードが違う。
final class InvalidCredentialsException extends EnDenkiException {
  const new([
    super.message = 'お客様IDまたはパスワードが正しくありません',
  ]);
}

/// 通信できない (圏外・タイムアウトなど)。
final class NetworkException extends EnDenkiException {
  const new([
    super.message = '通信に失敗しました。接続を確認してもう一度お試しください',
  ]);
}

/// サーバーが想定外の応答を返した (メンテナンス・サイト改修など)。
final class UnexpectedResponseException extends EnDenkiException {
  const new([this.detail]) : super('enひかり電気のサイトから想定外の応答がありました。時間をおいてお試しください');

  /// 原因の手がかり (見つからなかった要素や HTTP ステータス)。
  final String? detail;

  @override
  String toString() => detail == null ? message : '$message ($detail)';
}

/// enひかり電気マイページ (https://enhikari.jp/denki/) へ端末から直接アクセスする。
class EnDenkiClient {
  new({Dio? dio, Talker? log}) : _dio = dio ?? Dio(), _log = log ?? appLog {
    _dio.interceptors
      ..add(CookieManager(_cookies))
      ..add(
        // ID・パスワード・Cookie・明細の HTML を残さないよう、URL とステータスだけ記録する。
        TalkerDioLogger(
          talker: _log,
          settings: const TalkerDioLoggerSettings(
            printRequestData: false,
            printResponseData: false,
            printErrorData: false,
            printErrorHeaders: false,
          ),
        ),
      );
    _dio.options
      ..baseUrl = baseUrl
      ..connectTimeout = const Duration(seconds: 15)
      ..sendTimeout = const Duration(seconds: 15)
      ..receiveTimeout = const Duration(seconds: 30)
      ..responseType = ResponseType.plain
      // リダイレクト先でログイン成否を判定するため自前で辿る。
      ..followRedirects = false
      ..validateStatus = (status) => status != null && status < 400;
  }

  static const baseUrl = 'https://enhikari.jp/denki/index.php';
  static final Uri siteUri = Uri.parse('$baseUrl/login');
  static const _loginPath = '/login';

  final Dio _dio;
  final Talker _log;

  // セッション Cookie はメモリにだけ保持し、取得のたびに破棄する。
  final _cookies = CookieJar();

  /// ログインしてご利用明細を取得する。
  ///
  /// 毎回新しいセッションでログインし直すため、セッション切れを考慮しなくてよい。
  Future<Statement> fetchStatement(
    Credentials credentials, {
    DateTime Function() now = DateTime.now,
  }) async {
    await _cookies.deleteAll();
    try {
      final loginPage = await _dio.get<String>(_loginPath);
      final loginHtml = loginPage.data ?? '';
      final token = EnDenkiParser.csrfToken(loginHtml);
      if (token == null) throw PageStructureException('ログイン', 'input[name="_token"]');
      final news = EnDenkiParser.parseNews(loginHtml);

      final posted = await _dio.post<String>(
        _loginPath,
        data: {
          '_token': token,
          'login': credentials.customerId,
          'password': credentials.password,
        },
        options: Options(contentType: Headers.formUrlEncodedContentType),
      );

      final location = _redirectTarget(posted);
      if (location == null) {
        // リダイレクトされない = ログインフォームが再表示されている。
        throw _invalid(EnDenkiParser.loginError(posted.data ?? ''));
      }
      if (_isLogin(location)) {
        final back = await _dio.getUri<String>(location);
        throw _invalid(EnDenkiParser.loginError(back.data ?? ''));
      }

      final home = await _dio.getUri<String>(location);
      final next = _redirectTarget(home);
      if (next != null) {
        if (_isLogin(next)) throw const InvalidCredentialsException();
        throw UnexpectedResponseException('${location.path} から ${next.path} へ転送されました');
      }

      final statement = EnDenkiParser.parseStatement(
        home.data ?? '',
        news: news,
        fetchedAt: now(),
        onSkipped: (reason) => _log.warning('読み取れない明細を飛ばしました ($reason)'),
      );
      _log.info('明細を取得しました (${statement.bills.length} か月分)');
      return statement;
    } on PageStructureException catch (e) {
      _log.error('ページの構造が想定と違います (${e.message})');
      throw UnexpectedResponseException(e.message);
    } on InvalidCredentialsException catch (e) {
      _log.warning('ログインできませんでした (${e.message})');
      rethrow;
    } on DioException catch (e) {
      throw switch (e.type) {
        DioExceptionType.badResponse => UnexpectedResponseException('HTTP ${e.response?.statusCode}'),
        _ when e.error is EnDenkiException => e.error! as EnDenkiException,
        _ => const NetworkException(),
      };
    } finally {
      await _cookies.deleteAll();
    }
  }

  Uri? _redirectTarget(Response<String> response) {
    // POST への 302 は dart:io の isRedirect が false になるため、ステータスコードで判定する。
    final status = response.statusCode ?? 0;
    if (status < 300 || status >= 400) return null;
    final location = response.headers.value(HttpHeaders.locationHeader);
    if (location == null) return null;
    return response.realUri.resolve(location);
  }

  bool _isLogin(Uri uri) => uri.path.endsWith(_loginPath);
}

/// サイトのエラーメッセージがあればそれを、無ければ既定の文言を使う。
InvalidCredentialsException _invalid(String? message) =>
    message == null ? const InvalidCredentialsException() : InvalidCredentialsException(message);
