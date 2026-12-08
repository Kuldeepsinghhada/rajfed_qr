import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:rajfed_qr/AadhaarAuth/aadhaar_auth_service.dart';
import 'package:rajfed_qr/AadhaarAuth/aadhaar_config.dart';
import 'package:rajfed_qr/AadhaarAuth/aadhaar_sdk_channel.dart';
import 'package:rajfed_qr/AadhaarAuth/models/aadhaar_auth_models.dart';

/// Reusable screen for DoIT&C Aadhaar Authentication Mobile SDK v1.0.
///
/// Can be opened standalone via [AadhaarAuthScreen.routeName] or pushed with
/// `returnResultOnSuccess: true` to receive [AadhaarS2SResponse] via `Navigator.pop`.
class AadhaarAuthScreen extends StatefulWidget {
  static const String routeName = '/aadhaar-auth';

  const AadhaarAuthScreen({
    super.key,
    this.initialAadhaarNo = '',
    this.initialRequestType = AadhaarRequestType.yesNoAuth,
    this.initialPurpose = AadhaarConfig.defaultPurpose,
    this.initialModalities = const {AadhaarAuthModality.all},
    this.returnResultOnSuccess = false,
  });

  final String initialAadhaarNo;
  final AadhaarRequestType initialRequestType;
  final String initialPurpose;
  final Set<AadhaarAuthModality> initialModalities;
  final bool returnResultOnSuccess;

  @override
  State<AadhaarAuthScreen> createState() => _AadhaarAuthScreenState();
}

class _AadhaarAuthScreenState extends State<AadhaarAuthScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _aadhaarController;
  late final TextEditingController _purposeController;

  // PI controllers
  final _piNameController = TextEditingController();
  final _piLNameController = TextEditingController();
  final _piDobController = TextEditingController();
  final _piAgeController = TextEditingController();
  final _piPhoneController = TextEditingController();
  final _piEmailController = TextEditingController();
  String _piGender = '';

  // PA controllers
  final _paCoController = TextEditingController();
  final _paHouseController = TextEditingController();
  final _paStreetController = TextEditingController();
  final _paLmController = TextEditingController();
  final _paLocController = TextEditingController();
  final _paVtcController = TextEditingController();
  final _paSubdistController = TextEditingController();
  final _paDistController = TextEditingController();
  final _paPcController = TextEditingController();
  final _paPoController = TextEditingController();

  late AadhaarRequestType _requestType;
  late Set<AadhaarAuthModality> _selectedModalities;

  bool? _sdkAvailable;
  bool _isSubmitting = false;
  AadhaarAuthFlowResult? _lastResult;

  bool get _isIOS => !kIsWeb && Platform.isIOS;

  @override
  void initState() {
    super.initState();
    _aadhaarController = TextEditingController(text: widget.initialAadhaarNo);
    _purposeController = TextEditingController(text: widget.initialPurpose);
    _requestType = widget.initialRequestType;
    _selectedModalities = Set<AadhaarAuthModality>.from(
      widget.initialModalities.isEmpty
          ? {AadhaarAuthModality.all}
          : widget.initialModalities,
    );
    _checkSdkAvailability();
  }

  @override
  void dispose() {
    _aadhaarController.dispose();
    _purposeController.dispose();
    _piNameController.dispose();
    _piLNameController.dispose();
    _piDobController.dispose();
    _piAgeController.dispose();
    _piPhoneController.dispose();
    _piEmailController.dispose();
    _paCoController.dispose();
    _paHouseController.dispose();
    _paStreetController.dispose();
    _paLmController.dispose();
    _paLocController.dispose();
    _paVtcController.dispose();
    _paSubdistController.dispose();
    _paDistController.dispose();
    _paPcController.dispose();
    _paPoController.dispose();
    super.dispose();
  }

  Future<void> _checkSdkAvailability() async {
    final available = await AadhaarSdkChannel.instance.isSdkAvailable();
    if (mounted) {
      setState(() => _sdkAvailable = available);
    }
  }

  void _toggleModality(AadhaarAuthModality modality) {
    setState(() {
      if (modality == AadhaarAuthModality.all) {
        _selectedModalities = {AadhaarAuthModality.all};
        return;
      }
      _selectedModalities.remove(AadhaarAuthModality.all);
      if (_selectedModalities.contains(modality)) {
        _selectedModalities.remove(modality);
      } else {
        _selectedModalities.add(modality);
      }
      if (_selectedModalities.isEmpty) {
        _selectedModalities = {AadhaarAuthModality.all};
      }
    });
  }

  Future<void> _startAuthentication() async {
    if (!_formKey.currentState!.validate()) return;

    final request = AadhaarAuthRequest(
      appCode: AadhaarConfig.appCode,
      requestId: AadhaarConfig.generateRequestId(),
      requestType: _requestType.code,
      aadhaarNo: _aadhaarController.text.trim(),
      purpose: _purposeController.text.trim(),
      authModality: AadhaarAuthModality.formatModalities(_selectedModalities),
      piName: _piNameController.text.trim(),
      piLName: _piLNameController.text.trim(),
      piDob: _piDobController.text.trim(),
      piGender: _piGender,
      piAge: _piAgeController.text.trim(),
      piPhone: _piPhoneController.text.trim(),
      piEmail: _piEmailController.text.trim(),
      paCo: _paCoController.text.trim(),
      paHouse: _paHouseController.text.trim(),
      paStreet: _paStreetController.text.trim(),
      paLm: _paLmController.text.trim(),
      paLoc: _paLocController.text.trim(),
      paVtc: _paVtcController.text.trim(),
      paSubdist: _paSubdistController.text.trim(),
      paDist: _paDistController.text.trim(),
      paPc: _paPcController.text.trim(),
      paPo: _paPoController.text.trim(),
    );

    setState(() {
      _isSubmitting = true;
      _lastResult = null;
    });

    final result = await AadhaarAuthService.instance.authenticate(request);

    if (!mounted) return;
    setState(() {
      _isSubmitting = false;
      _lastResult = result;
    });

    if (result.success &&
        widget.returnResultOnSuccess &&
        result.s2sResponse != null) {
      Navigator.of(context).pop(result.s2sResponse);
    }
  }

  @override
  Widget build(BuildContext context) {
    final showPiSection = _selectedModalities.contains(AadhaarAuthModality.pi);
    final showPaSection = _selectedModalities.contains(AadhaarAuthModality.pa);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Aadhaar Authentication'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _SdkStatusBanner(sdkAvailable: _sdkAvailable),
                const SizedBox(height: 16),

                // Request Type
                Text(
                  'Request Type',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 8),
                SegmentedButton<AadhaarRequestType>(
                  segments: AadhaarRequestType.values
                      .map(
                        (type) => ButtonSegment<AadhaarRequestType>(
                          value: type,
                          label: Text(
                            type == AadhaarRequestType.yesNoAuth
                                ? 'Yes / No Auth'
                                : 'e-KYC Auth',
                          ),
                        ),
                      )
                      .toList(),
                  selected: {_requestType},
                  onSelectionChanged: (selection) {
                    setState(() => _requestType = selection.first);
                  },
                ),
                const SizedBox(height: 16),

                // Authentication Modality
                Text(
                  'Authentication Modality',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: AadhaarAuthModality.values.map((modality) {
                    final unsupportedOnIos = _isIOS &&
                        (modality == AadhaarAuthModality.finger ||
                            modality == AadhaarAuthModality.iris);
                    final isSelected = _selectedModalities.contains(modality);
                    final label = unsupportedOnIos
                        ? '${modality.label} (Android)'
                        : modality.label;

                    return FilterChip(
                      label: Text(label),
                      selected: isSelected,
                      onSelected: unsupportedOnIos
                          ? null
                          : (_) => _toggleModality(modality),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                // Aadhaar / VID / Reference Number
                TextFormField(
                  controller: _aadhaarController,
                  keyboardType: TextInputType.number,
                  maxLength: 19,
                  decoration: const InputDecoration(
                    labelText: 'Aadhaar / VID / Ref No. (Optional)',
                    hintText: '12-digit Aadhaar, 16-digit VID, or 19-digit Ref',
                    counterText: '',
                  ),
                  validator: (value) {
                    final trimmed = (value ?? '').trim();
                    if (trimmed.isEmpty) return null;
                    if (!RegExp(r'^\d{12,19}$').hasMatch(trimmed)) {
                      return 'Enter 12 to 19 digits';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),

                // Purpose / Scheme Code
                TextFormField(
                  controller: _purposeController,
                  maxLength: 5,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    labelText: 'Purpose / Scheme Code *',
                    hintText: 'Max 5 chars (issued by DoIT&C)',
                    counterText: '',
                  ),
                  validator: (value) {
                    final trimmed = (value ?? '').trim();
                    if (trimmed.isEmpty) return 'Purpose / Scheme Code is required';
                    if (trimmed.length > 5) return 'Max 5 characters allowed';
                    return null;
                  },
                ),

                if (showPiSection) ...[
                  const SizedBox(height: 16),
                  _buildPiSection(),
                ],

                if (showPaSection) ...[
                  const SizedBox(height: 16),
                  _buildPaSection(),
                ],

                const SizedBox(height: 20),

                ElevatedButton.icon(
                  onPressed: _isSubmitting ? null : _startAuthentication,
                  icon: _isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.verified_user_outlined),
                  label: Text(
                    _isSubmitting
                        ? 'Authenticating...'
                        : 'Proceed to Aadhaar Authentication',
                  ),
                ),

                if (_lastResult != null) ...[
                  const SizedBox(height: 20),
                  _AadhaarResultCard(result: _lastResult!),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPiSection() {
    return ExpansionTile(
      initiallyExpanded: true,
      title: const Text(
        'Personal Identity (PI) Details',
        style: TextStyle(fontWeight: FontWeight.w600),
      ),
      childrenPadding: const EdgeInsets.only(top: 8, bottom: 8),
      children: [
        TextFormField(
          controller: _piNameController,
          decoration: const InputDecoration(labelText: 'Full Name (English)'),
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: _piLNameController,
          decoration: const InputDecoration(labelText: 'Full Name (Hindi)'),
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: _piDobController,
          decoration: const InputDecoration(
            labelText: 'Date of Birth (YYYY-MM-DD or YYYY)',
          ),
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(
          initialValue: _piGender,
          decoration: const InputDecoration(labelText: 'Gender'),
          items: const [
            DropdownMenuItem(value: '', child: Text('Not specified')),
            DropdownMenuItem(value: 'M', child: Text('Male (M)')),
            DropdownMenuItem(value: 'F', child: Text('Female (F)')),
            DropdownMenuItem(value: 'T', child: Text('Transgender (T)')),
          ],
          onChanged: (v) => setState(() => _piGender = v ?? ''),
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: _piAgeController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Age (Integer)'),
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: _piPhoneController,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(labelText: 'Mobile Number'),
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: _piEmailController,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: 'Email Address'),
        ),
      ],
    );
  }

  Widget _buildPaSection() {
    return ExpansionTile(
      initiallyExpanded: true,
      title: const Text(
        'Personal Address (PA) Details',
        style: TextStyle(fontWeight: FontWeight.w600),
      ),
      childrenPadding: const EdgeInsets.only(top: 8, bottom: 8),
      children: [
        TextFormField(
          controller: _paCoController,
          decoration: const InputDecoration(labelText: 'Care Of (C/O)'),
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: _paHouseController,
          decoration: const InputDecoration(labelText: 'House / Building'),
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: _paStreetController,
          decoration: const InputDecoration(labelText: 'Street / Road / Lane'),
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: _paLmController,
          decoration: const InputDecoration(labelText: 'Landmark'),
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: _paLocController,
          decoration: const InputDecoration(labelText: 'Locality / Colony'),
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: _paVtcController,
          decoration: const InputDecoration(labelText: 'Village / Town / City'),
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: _paSubdistController,
          decoration: const InputDecoration(labelText: 'Sub-district / Tehsil'),
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: _paDistController,
          decoration: const InputDecoration(labelText: 'District'),
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: _paPcController,
          keyboardType: TextInputType.number,
          maxLength: 6,
          decoration: const InputDecoration(
            labelText: 'Postal Code (6-digit PIN)',
            counterText: '',
          ),
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: _paPoController,
          decoration: const InputDecoration(labelText: 'Post Office'),
        ),
      ],
    );
  }
}

class _SdkStatusBanner extends StatelessWidget {
  const _SdkStatusBanner({required this.sdkAvailable});

  final bool? sdkAvailable;

  @override
  Widget build(BuildContext context) {
    final bool ready = sdkAvailable == true;
    final Color bgColor = sdkAvailable == null
        ? Colors.grey.shade100
        : (ready ? Colors.green.shade50 : Colors.amber.shade50);
    final Color borderColor = sdkAvailable == null
        ? Colors.grey.shade300
        : (ready ? Colors.green.shade400 : Colors.amber.shade400);
    final IconData icon = sdkAvailable == null
        ? Icons.hourglass_empty
        : (ready ? Icons.check_circle_outline : Icons.info_outline);

    final String message = sdkAvailable == null
        ? 'Checking native DoIT&C Aadhaar SDK status...'
        : (ready
            ? 'Native DoIT&C Aadhaar SDK is ready.'
            : 'Native SDK binary (.aar / .xcframework) is not attached yet. '
                'See lib/AadhaarAuth/README.md to drop in DoIT&C binaries & credentials.');

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _AadhaarResultCard extends StatelessWidget {
  const _AadhaarResultCard({required this.result});

  final AadhaarAuthFlowResult result;

  @override
  Widget build(BuildContext context) {
    final s2s = result.s2sResponse;
    final bool ok = result.success && s2s != null;

    Uint8List? photoBytes;
    if (s2s != null && s2s.pht.trim().isNotEmpty) {
      try {
        photoBytes = base64Decode(s2s.pht.trim());
      } catch (_) {
        photoBytes = null;
      }
    }

    return Card(
      elevation: 0,
      color: ok ? Colors.green.shade50 : Colors.red.shade50,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: ok ? Colors.green.shade300 : Colors.red.shade300,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  ok ? Icons.verified : Icons.error_outline,
                  color: ok ? Colors.green.shade700 : Colors.red.shade700,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    ok
                        ? 'Aadhaar Authentication Successful'
                        : 'Aadhaar Authentication Failed',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: ok ? Colors.green.shade900 : Colors.red.shade900,
                    ),
                  ),
                ),
              ],
            ),
            if (result.errorMessage.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                result.errorMessage,
                style: TextStyle(color: Colors.red.shade900),
              ),
            ],
            if (s2s != null) ...[
              const Divider(height: 20),
              if (photoBytes != null) ...[
                Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.memory(
                      photoBytes,
                      width: 96,
                      height: 112,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              _row('Status', s2s.status),
              _row('Message', s2s.message),
              _row('Request ID', s2s.requestId),
              _row('Transaction No', s2s.trnNo),
              _row('Modality', s2s.authModality),
              _row('Response Code', s2s.responseCode),
              _row('UIDAI Code', s2s.uidaiResponseCode),
              _row('UUID (Ref No)', s2s.uuid),
              _row('UID Token', s2s.uidToken),
              if (s2s.name.isNotEmpty) _row('Name', s2s.name),
              if (s2s.nameHi.isNotEmpty) _row('Name (Hindi)', s2s.nameHi),
              if (s2s.dob.isNotEmpty) _row('DOB', s2s.dob),
              if (s2s.gender.isNotEmpty) _row('Gender', s2s.gender),
              if (s2s.formattedAddress.isNotEmpty)
                _row('Address', s2s.formattedAddress),
            ],
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    if (value.trim().isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontSize: 13)),
          ),
        ],
      ),
    );
  }
}
