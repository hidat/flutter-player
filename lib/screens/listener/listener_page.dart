import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_player/services/station_service.dart';

import '../../entities/sessions/listener_profile.dart';
import '../common/app_nav_bar.dart';
import 'verify_code_page.dart';

/// The listener's page.
///
/// Shows the listener's name when [StationService.listenerProfile] is set.
/// Otherwise asks for an email address, so the listener can save their
/// stuff, or retrieve it from another device.
class const ListenerPage({super.key}) extends StatefulWidget {
  @override
  State<ListenerPage> createState() => _ListenerPageState();
}

class _ListenerPageState extends State<ListenerPage> {
  final _stationService = StationService();
  final _emailController = TextEditingController();
  var _isSending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    // Rebuild as the email is typed, to enable or disable the button.
    _emailController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = _stationService.listenerProfile;
    return CupertinoPageScaffold(
      navigationBar: appNavBar(
        title: const Text('Listener'),
        current: AppSection.listener,
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: profile != null
              ? _ListenerDetails(profile)
              : _buildEmailForm(context),
        ),
      ),
    );
  }

  Widget _buildEmailForm(BuildContext context) {
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    final email = _emailController.text.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Enter your email to save your stuff, or to get it back on this device.',
          style: TextStyle(fontSize: 15, color: secondary),
        ),
        const SizedBox(height: 16),
        CupertinoTextField(
          controller: _emailController,
          placeholder: 'Email',
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          autocorrect: false,
          enableSuggestions: false,
          textInputAction: TextInputAction.done,
          enabled: !_isSending,
          onSubmitted: (_) {
            if (_isValidEmail(email)) _saveOrRetrieve(email);
          },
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
          onPressed: _isValidEmail(email) && !_isSending
              ? () => _saveOrRetrieve(email)
              : null,
          child: _isSending
              ? const CupertinoActivityIndicator(color: CupertinoColors.white)
              : const Text('Save/Retrieve my Stuff'),
        ),
      ],
    );
  }

  /// Emails a one time code to [email], then asks for it on a
  /// [VerifyCodePage]. Rebuilds once the code is verified, to show the
  /// listener's profile.
  Future<void> _saveOrRetrieve(String email) async {
    if (_isSending) return;
    setState(() {
      _isSending = true;
      _error = null;
    });

    var sent = false;
    try {
      sent = await _stationService.emailLink(email);
    } catch (e) {
      debugPrint('Sending email link failed: $e');
    }
    if (!mounted) return;
    setState(() {
      _isSending = false;
      if (!sent) {
        _error = "We couldn't send a code to that email. Please try again.";
      }
    });
    if (!sent) return;

    final verified = await Navigator.of(context).push<bool>(
      CupertinoPageRoute(
        title: 'Enter Code',
        builder: (context) => VerifyCodePage(email),
      ),
    );
    if (mounted && verified == true) {
      setState(() {});
    }
  }

  /// A loose check that [email] could be an address: something@something.tld.
  /// The server does the real validation.
  bool _isValidEmail(String email) =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
}

/// The listener's name, falling back to their email.
class const _ListenerDetails(final ListenerProfile profile)
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final name = profile.name;
    final email = profile.email;
    final hasName = name != null && name.trim().isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          hasName ? name : (email ?? 'Listener'),
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
        ),
        if (hasName && email != null && email.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              email,
              style: TextStyle(
                fontSize: 15,
                color: CupertinoColors.secondaryLabel.resolveFrom(context),
              ),
            ),
          ),
      ],
    );
  }
}
