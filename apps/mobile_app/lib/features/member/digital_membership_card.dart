
import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import 'membership_model.dart';
import 'membership_service.dart';
import 'member_profile_model.dart';

class DigitalMembershipCard extends StatefulWidget {
  final MembershipModel membership;
  final MemberProfileModel profile;

  const DigitalMembershipCard({
    super.key,
    required this.membership,
    required this.profile,
  });

  @override
  State<DigitalMembershipCard> createState() =>
      _DigitalMembershipCardState();
}

class _DigitalMembershipCardState
    extends State<DigitalMembershipCard> {
  static const Color _navy = Color(0xFF102438);
  static const Color _orange = Color(0xFFF4510B);
  static const Color _muted = Color(0xFFADB9C8);

  MemberQrModel? _qr;
  Timer? _timer;
  int _remainingSeconds = 0;
  bool _isLoading = false;
  String? _error;

  bool get _profileIsActive =>
      widget.profile.status.trim().toUpperCase() == 'ACTIVE';

  bool get _canGenerateQr =>
      widget.membership.canAccessAttendance && _profileIsActive;

  String get _membershipMessage {
    if (widget.membership.hasExpired) {
      return 'Your membership has expired. Please renew your membership to access attendance.';
    }

    if (widget.membership.isFrozen) {
      return 'Your membership is currently frozen. QR attendance is unavailable.';
    }

    if (widget.membership.isPending) {
      return 'Your membership is pending activation. Please contact reception.';
    }

    if (!_profileIsActive) {
      return 'Your member account is inactive. Please contact gym reception.';
    }

    if (!widget.membership.isActive) {
      return 'An active membership is required to access attendance.';
    }

    return 'Generate your QR to mark gym attendance.';
  }

  String get _membershipStatusLabel {
    if (widget.membership.hasExpired) return 'EXPIRED';
    if (widget.membership.isFrozen) return 'FROZEN';
    if (widget.membership.isPending) return 'PENDING';
    if (!_profileIsActive) return 'INACTIVE';
    if (widget.membership.isActive) return 'ACTIVE';

    return widget.membership.status.toUpperCase();
  }

  Color get _membershipStatusColor {
    if (widget.membership.hasExpired ||
        widget.membership.isFrozen ||
        !_profileIsActive) {
      return Colors.redAccent;
    }

    if (widget.membership.isPending) {
      return Colors.orangeAccent;
    }

    if (widget.membership.isActive) {
      return Colors.greenAccent;
    }

    return _muted;
  }

  @override
  void initState() {
    super.initState();
    _generateQr();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _generateQr() async {
    if (_isLoading || !mounted) return;

    if (!_canGenerateQr) {
      _timer?.cancel();

      setState(() {
        _qr = null;
        _remainingSeconds = 0;
        _error = null;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    _timer?.cancel();

    try {
      final result = await MembershipService.generateMyQr();

      if (!mounted) return;

      final seconds = result.qrTokenExpiresAt
          .difference(DateTime.now())
          .inSeconds;

      if (seconds <= 0) {
        setState(() {
          _qr = null;
          _remainingSeconds = 0;
          _error = 'QR expired. Please generate a new one.';
          _isLoading = false;
        });
        return;
      }

      setState(() {
        _qr = result;
        _remainingSeconds = seconds;
        _isLoading = false;
      });

      _startCountdown();
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _qr = null;
        _remainingSeconds = 0;
        _error = _getFriendlyError(error);
        _isLoading = false;
      });
    }
  }

  String _getFriendlyError(Object error) {
    final message = error.toString().toLowerCase();

    if (message.contains('socketexception') ||
        message.contains('connection refused') ||
        message.contains('network is unreachable') ||
        message.contains('failed host lookup')) {
      return 'Unable to connect to the server. Please check your internet connection.';
    }

    if (message.contains('timeout') ||
        message.contains('timed out')) {
      return 'Request timed out. Please try again.';
    }

    if (message.contains('401') ||
        message.contains('unauthorized')) {
      return 'Your session has expired. Please log in again.';
    }

    if (message.contains('403') ||
        message.contains('forbidden')) {
      return 'You are not allowed to generate this QR code.';
    }

    if (message.contains('404')) {
      return 'Membership information could not be found.';
    }

    return 'Unable to generate QR code right now. Please try again.';
  }

  void _startCountdown() {
    _timer?.cancel();

    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }

        if (_remainingSeconds <= 1) {
          timer.cancel();

          setState(() {
            _remainingSeconds = 0;
            _qr = null;
            _error = 'QR expired. Please generate a new one.';
          });
        } else {
          setState(() {
            _remainingSeconds--;
          });
        }
      },
    );
  }

  String get _countdownText {
    final minutes = _remainingSeconds ~/ 60;
    final seconds = _remainingSeconds % 60;

    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  Widget _buildQrImage() {
    final dataUrl = _qr?.qrCodeDataUrl ?? '';

    try {
      final base64Data = dataUrl.split(',').last;

      return Image.memory(
        base64Decode(base64Data),
        width: 210,
        height: 210,
        fit: BoxFit.contain,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => const Icon(
          Icons.qr_code_rounded,
          size: 100,
          color: Colors.grey,
        ),
      );
    } catch (_) {
      return const Icon(
        Icons.qr_code_rounded,
        size: 100,
        color: Colors.grey,
      );
    }
  }

  Widget _buildStatusBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: _membershipStatusColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _membershipStatusColor.withValues(alpha: 0.5),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _canGenerateQr
                ? Icons.verified_rounded
                : Icons.info_outline_rounded,
            size: 15,
            color: _membershipStatusColor,
          ),
          const SizedBox(width: 6),
          Text(
            _membershipStatusLabel,
            style: TextStyle(
              color: _membershipStatusColor,
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessage() {
    final message = _canGenerateQr
        ? (_error ?? _membershipMessage)
        : _membershipMessage;

    final hasError = _error != null && _canGenerateQr;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: hasError
            ? Colors.redAccent.withValues(alpha: 0.10)
            : Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: hasError
              ? Colors.redAccent.withValues(alpha: 0.3)
              : Colors.white.withValues(alpha: 0.08),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            hasError
                ? Icons.error_outline_rounded
                : Icons.info_outline_rounded,
            color: hasError ? Colors.redAccent : _muted,
            size: 19,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              message,
              textAlign: TextAlign.left,
              style: TextStyle(
                color: hasError ? Colors.redAccent : _muted,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canGenerate = _canGenerateQr;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _navy,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFF354B60),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.qr_code_2_rounded,
                color: Color(0xFFFF762D),
                size: 25,
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'DIGITAL MEMBERSHIP CARD',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
              ),
              Icon(
                canGenerate
                    ? Icons.verified_rounded
                    : Icons.info_outline_rounded,
                color: canGenerate
                    ? Colors.greenAccent
                    : Colors.orangeAccent,
              ),
            ],
          ),

          const SizedBox(height: 22),

          Text(
            widget.profile.fullName.isEmpty
                ? 'Member'
                : widget.profile.fullName,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            'ID: ${widget.profile.memberCode.isEmpty ? 'N/A' : widget.profile.memberCode}',
            style: const TextStyle(
              color: _muted,
              fontSize: 12,
              letterSpacing: 1,
            ),
          ),

          const SizedBox(height: 12),

          _buildStatusBadge(),

          const SizedBox(height: 18),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Center(
              child: _isLoading
                  ? const SizedBox(
                      height: 210,
                      child: Center(
                        child: CircularProgressIndicator(
                          color: _orange,
                        ),
                      ),
                    )
                  : _qr != null && canGenerate
                      ? _buildQrImage()
                      : SizedBox(
                          height: 210,
                          child: Center(
                            child: Icon(
                              canGenerate
                                  ? Icons.qr_code_2_rounded
                                  : Icons.lock_outline_rounded,
                              size: 75,
                              color: Colors.grey.shade400,
                            ),
                          ),
                        ),
            ),
          ),

          const SizedBox(height: 16),

          if (_qr != null && canGenerate) ...[
            const Text(
              'QR CODE EXPIRES IN',
              style: TextStyle(
                color: _muted,
                fontSize: 10,
                letterSpacing: 1.5,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              _countdownText,
              style: const TextStyle(
                color: Color(0xFFFF762D),
                fontSize: 27,
                fontWeight: FontWeight.w900,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ] else ...[
            _buildMessage(),
          ],

          const SizedBox(height: 16),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isLoading || !canGenerate
                  ? null
                  : _generateQr,
              icon: Icon(
                _isLoading
                    ? Icons.hourglass_top_rounded
                    : _qr == null
                        ? Icons.qr_code_rounded
                        : Icons.refresh_rounded,
              ),
              label: Text(
                _isLoading
                    ? 'Generating QR...'
                    : _qr == null
                        ? 'Generate QR Code'
                        : 'Refresh QR Code',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: _orange,
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.grey.shade700,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          const Text(
            'Show this QR code at the gym reception for attendance.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _muted,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
