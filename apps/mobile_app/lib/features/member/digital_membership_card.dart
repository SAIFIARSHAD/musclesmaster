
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
    if (_isLoading) return;

    if (!widget.membership.isActive ||
        widget.profile.status.toUpperCase() != 'ACTIVE') {
      setState(() {
        _error = 'An active membership is required to generate QR.';
        _qr = null;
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
        _error = error.toString();
        _isLoading = false;
      });
    }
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

  @override
  Widget build(BuildContext context) {
    final canGenerate = widget.membership.isActive &&
        widget.profile.status.toUpperCase() == 'ACTIVE';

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
          const Row(
            children: [
              Icon(
                Icons.qr_code_2_rounded,
                color: Color(0xFFFF762D),
                size: 25,
              ),
              SizedBox(width: 10),
              Expanded(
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
                Icons.verified_rounded,
                color: Colors.greenAccent,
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
                  : _qr != null
                      ? _buildQrImage()
                      : SizedBox(
                          height: 210,
                          child: Center(
                            child: Icon(
                              Icons.qr_code_2_rounded,
                              size: 100,
                              color: Colors.grey.shade400,
                            ),
                          ),
                        ),
            ),
          ),

          const SizedBox(height: 16),

          if (_qr != null) ...[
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
          ] else if (!_isLoading) ...[
            Text(
              _error ??
                  (canGenerate
                      ? 'Generate your QR to mark gym attendance.'
                      : 'Active membership required.'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _muted,
                fontSize: 12,
              ),
            ),
          ],

          const SizedBox(height: 16),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isLoading || !canGenerate
                  ? null
                  : _generateQr,
              icon: Icon(
                _qr == null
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
