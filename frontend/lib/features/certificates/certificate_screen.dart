import 'package:flutter/material.dart';
import 'package:frontend/core/api_client.dart';
import 'package:frontend/core/theme.dart';
import 'package:url_launcher/url_launcher.dart';

class CertificateScreen extends StatefulWidget {
  const CertificateScreen({super.key});

  @override
  State<CertificateScreen> createState() => _CertificateScreenState();
}

class _CertificateScreenState extends State<CertificateScreen> {
  List<dynamic> _certificates = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchCertificates();
  }

  Future<void> _fetchCertificates() async {
    try {
      final response = await ApiClient().getCertificates();
      setState(() {
        _certificates = response.data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Certificates')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _certificates.isEmpty
              ? const Center(child: Text('No certificates issued yet.'))
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  itemCount: _certificates.length,
                  separatorBuilder: (context, index) => const Divider(indent: 24, endIndent: 24),
                  itemBuilder: (context, index) {
                    final cert = _certificates[index];
                    return _buildCertificateItem(cert);
                  },
                ),
    );
  }

  Widget _buildCertificateItem(dynamic cert) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(cert['event_title'], style: theme.textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text('Issued on ${cert['issue_date'].toString().split('T')[0]}', style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => _downloadCertificate(cert['pdf_file']),
                icon: const Icon(Icons.file_download_outlined, color: AppTheme.primary),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text('ID: ${cert['certificate_id']}', style: theme.textTheme.bodySmall?.copyWith(fontFamily: 'monospace')),
        ],
      ),
    );
  }

  Future<void> _downloadCertificate(String? url) async {
    if (url == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Certificate file not found')),
      );
      return;
    }
    
    String finalUrl = url;
    if (!url.startsWith('http')) {
      String baseUrl = ApiClient.baseUrl;
      if (baseUrl.endsWith('/api')) {
        baseUrl = baseUrl.substring(0, baseUrl.length - 4); 
      }
      if (baseUrl.endsWith('/')) {
        baseUrl = baseUrl.substring(0, baseUrl.length - 1);
      }
      finalUrl = '$baseUrl${url.startsWith('/') ? '' : '/'}$url';
    }

    try {
      final uri = Uri.parse(finalUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        throw 'Could not launch $finalUrl';
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to open certificate: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
