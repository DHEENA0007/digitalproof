class CertificateModel {
  final int id;
  final String certificateId;
  final String issueDate;
  final String verificationHash;
  final String? pdfFile;
  final String status;
  final String? userName;
  final String? eventTitle;

  CertificateModel({
    required this.id,
    required this.certificateId,
    required this.issueDate,
    required this.verificationHash,
    this.pdfFile,
    this.status = 'VALID',
    this.userName,
    this.eventTitle,
  });

  factory CertificateModel.fromJson(Map<String, dynamic> json) {
    return CertificateModel(
      id: json['id'],
      certificateId: json['certificate_id'] ?? '',
      issueDate: json['issue_date'] ?? '',
      verificationHash: json['verification_hash'] ?? '',
      pdfFile: json['pdf_file'],
      status: json['status'] ?? 'VALID',
      userName: json['user_name'],
      eventTitle: json['event_title'],
    );
  }

  bool get isValid => status == 'VALID';
}
