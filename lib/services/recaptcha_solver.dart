import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Gets the answer to the reCAPTCHA the library booking portal asks for
/// before each booking. Replaceable in tests.
abstract interface class RecaptchaSolver {
  /// The reCAPTCHA token, or null if the user gave up.
  Future<String?> solve(BuildContext context);
}

/// Runs Google's invisible reCAPTCHA of the portal in a web view, served as
/// if it were a page of the portal (the site key only works there). It
/// usually answers on its own; when Google wants a challenge the user solves
/// it in the same view.
class WebViewRecaptchaSolver implements RecaptchaSolver {
  const WebViewRecaptchaSolver();

  static const siteKey = '6Lc4WLgqAAAAAKsw4ZGfogOK4R5DLJV2aGBgEZ9v';
  static const pageUrl = 'https://prenotabiblio.sba.unimi.it/portalePlanning/';

  @override
  Future<String?> solve(BuildContext context) => showAppPanel<String>(
    context: context,
    title: 'Verifica di sicurezza',
    message: 'Il portale delle biblioteche chiede una verifica di Google.',
    builder: (context, close) => _RecaptchaView(onToken: close),
  );
}

/// Tall enough for Google's image challenge, when it shows one, but leaving
/// room on a [screen] of that height for the title and the button around it.
double captchaHeight(double screen) => (screen - 320).clamp(280.0, 480.0);

class _RecaptchaView extends StatefulWidget {
  const _RecaptchaView({required this.onToken});

  final void Function(String token) onToken;

  @override
  State<_RecaptchaView> createState() => _RecaptchaViewState();
}

class _RecaptchaViewState extends State<_RecaptchaView> {
  late final WebViewController _controller;
  bool _failed = false;
  bool _done = false;

  static const _html =
      '''
<!doctype html>
<html><head>
<meta name="viewport" content="width=device-width, initial-scale=1">
<style>html,body{margin:0;background:transparent;font-family:-apple-system,sans-serif}</style>
<script>
  function send(message) { Captcha.postMessage(message); }
  function onLoad() {
    var id = grecaptcha.render('captcha', {
      sitekey: '${WebViewRecaptchaSolver.siteKey}',
      size: 'invisible',
      callback: function (token) { send('token:' + token); },
      'expired-callback': function () { grecaptcha.reset(id); grecaptcha.execute(id); },
      'error-callback': function () { send('error'); }
    });
    grecaptcha.execute(id);
  }
</script>
<script src="https://www.google.com/recaptcha/api.js?onload=onLoad&render=explicit&hl=it" async defer onerror="send('error')"></script>
</head><body><div id="captcha"></div></body></html>
''';

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..addJavaScriptChannel('Captcha', onMessageReceived: _onMessage);
    _load();
  }

  void _load() => _controller.loadHtmlString(
    _html,
    baseUrl: WebViewRecaptchaSolver.pageUrl,
  );

  void _onMessage(JavaScriptMessage message) {
    if (_done || !mounted) return;
    final text = message.message;
    if (text.startsWith('token:') && text.length > 6) {
      _done = true;
      widget.onToken(text.substring(6));
    } else {
      setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AppText(
            'La verifica non è riuscita. Controlla la connessione e riprova.',
            tone: AppTextTone.muted,
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: 'Riprova',
            icon: AppIcons.refresh,
            variant: AppButtonVariant.outline,
            onPress: () {
              setState(() => _failed = false);
              _load();
            },
          ),
        ],
      );
    }
    return SizedBox(
      height: captchaHeight(MediaQuery.sizeOf(context).height),
      child: Stack(
        children: [
          const Center(child: AppSpinner(semanticLabel: 'Verifica in corso')),
          WebViewWidget(controller: _controller),
        ],
      ),
    );
  }
}

/// Declared by hand: riverpod_generator hangs on this file.
final recaptchaSolverProvider = Provider<RecaptchaSolver>(
  (ref) => const WebViewRecaptchaSolver(),
);
