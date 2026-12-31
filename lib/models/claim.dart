import 'claim_status.dart';

/// An ownership claim on a found item listing.
class Claim {
  final String id;
  final String listingId;
  final String listingOwnerId;
  final String listingTitle;
  final String claimantId;
  final String claimantName;
  final String message;
  final String? claimantContact;
  final ClaimStatus status;
  final String? ownerHandoverNote;
  final DateTime createdAt;
  final DateTime? decidedAt;

  const Claim({
    required this.id,
    required this.listingId,
    required this.listingOwnerId,
    required this.listingTitle,
    required this.claimantId,
    required this.claimantName,
    required this.message,
    this.claimantContact,
    required this.status,
    this.ownerHandoverNote,
    required this.createdAt,
    this.decidedAt,
  });

  bool get isPending => status == ClaimStatus.pending;
  bool get isDecided =>
      status == ClaimStatus.accepted || status == ClaimStatus.rejected;

  Map<String, dynamic> toMap() {
    return {
      'listingId': listingId,
      'listingOwnerId': listingOwnerId,
      'listingTitle': listingTitle,
      'claimantId': claimantId,
      'claimantName': claimantName,
      'message': message,
      'claimantContact': claimantContact ?? '',
      'status': status.name,
      'ownerHandoverNote': ownerHandoverNote ?? '',
      'createdAt': createdAt,
      'decidedAt': decidedAt,
    };
  }

  factory Claim.fromMap(String id, Map<String, dynamic> map) {
    return Claim(
      id: id,
      listingId: map['listingId'] as String,
      listingOwnerId: map['listingOwnerId'] as String,
      listingTitle: map['listingTitle'] as String,
      claimantId: map['claimantId'] as String,
      claimantName: map['claimantName'] as String,
      message: map['message'] as String,
      claimantContact: (map['claimantContact'] as String?)?.isNotEmpty == true
          ? map['claimantContact'] as String
          : null,
      status: ClaimStatus.values.byName(map['status'] as String),
      ownerHandoverNote:
          (map['ownerHandoverNote'] as String?)?.isNotEmpty == true
          ? map['ownerHandoverNote'] as String
          : null,
      createdAt: map['createdAt'] as DateTime,
      decidedAt: map['decidedAt'] as DateTime?,
    );
  }
}
