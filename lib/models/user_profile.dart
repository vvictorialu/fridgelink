import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {
  final String uid;
  String displayName;
  final String email;
  String? apartmentId;
  String? photoURL;   
  bool notifyGrocery;
  bool notifyExpiry;
  bool notifyMessage;
  String defaultSort;  // 'Category','Expiry','Priority'
  String privacy;      // 'Roommates','Private'

  UserProfile({
    required this.uid,
    required this.displayName,
    required this.email,
    this.apartmentId,
    this.photoURL,      
    this.notifyGrocery = true,
    this.notifyExpiry  = true,
    this.notifyMessage = true,
    this.defaultSort   = 'Category',
    this.privacy        = 'Roommates',
  });

  factory UserProfile.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return UserProfile(
      uid:           doc.id,
      displayName:   data['displayName']  as String? ?? '',
      email:         data['email']        as String,
      apartmentId:   data['apartmentId']  as String?,
      photoURL:      data['photoURL']     as String?,  
      notifyGrocery: data['notifyGrocery'] as bool? ?? true,
      notifyExpiry:  data['notifyExpiry']  as bool? ?? true,
      notifyMessage: data['notifyMessage'] as bool? ?? true,
      defaultSort:   data['defaultSort']  as String? ?? 'Category',
      privacy:       data['privacy']      as String? ?? 'Roommates',
    );
  }

  Map<String, dynamic> toMap() => {
        'displayName':   displayName,
        'apartmentId':   apartmentId,
        'photoURL':      photoURL,   
        'notifyGrocery': notifyGrocery,
        'notifyExpiry':  notifyExpiry,
        'notifyMessage': notifyMessage,
        'defaultSort':   defaultSort,
        'privacy':       privacy,
      };
}
