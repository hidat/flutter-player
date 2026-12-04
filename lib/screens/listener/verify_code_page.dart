import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

import '../../services/instance_service.dart';
import '../common/app_nav_bar.dart';

/// Asks for the six digit one time code emailed to [email], and checks it
/// with [InstanceService.verifyLink].
///
/// Pops with `true` once the code is accepted. A rejected code leaves the
/// listener here, with a message asking them to try again.
class const VerifyCodePage(final String email, {super.key})
    extends StatefulWidget {
  @override
  State<VerifyCodePage> createState() => _VerifyCodePageState();
}

class _VerifyCodePageState extends State<VerifyCodePage> {
  static const _codeLength = 6;

  final _instanceService = InstanceService();
  final _codeController = TextEditingController();
  var _isVerifying = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    // Rebuild as the code is typed, to enable or disable the button.
    _codeController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  bool get _canSubmit =>
      !_isVerifying && _codeController.text.length == _codeLength;

  Future<void> _submit() async {
    if (!_canSubmit) return;
    setState(() {
      _isVerifying = true;
      _error = null;
    });

    var verified = false;
    try {
      verified = await _instanceService.verifyLink(_codeController.text);
    } catch (e) {
      debugPrint('Verifying link code failed: $e');
    }
    if (!mounted) return;

    if (verified) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _isVerifying = false;
        _error = "That code didn't work. Check the code and try again.";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    return CupertinoPageScaffold(
      navigationBar: appNavBar(
        title: const Text('Enter Code'),
        current: AppSection.listener,
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'We sent a six digit code to ${widget.email}. Enter it below.',
                style: TextStyle(fontSize: 15, color: secondary),
              ),
              const SizedBox(height: 16),
              CupertinoTextField(
                controller: _codeController,
                placeholder: '000000',
                autofocus: true,
                enabled: !_isVerifying,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(_codeLength),
                ],
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 28, letterSpacing: 8),
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
              ),
              if (_error case final error?)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    error,
                    style: TextStyle(
                      fontSize: 15,
                      color: CupertinoColors.systemRed.resolveFrom(context),
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              CupertinoButton.filled(
                onPressed: _canSubmit ? _submit : null,
                child: _isVerifying
                    ? const CupertinoActivityIndicator(
                        color: CupertinoColors.white,
                      )
                    : const Text('Verify'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
