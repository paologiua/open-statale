class ProfileData {
  final String name;
  final String degreeType;
  final String degree;
  final int year;
  final String entryType;
  final String serialNumber;
  final String lastEnrolmentYear;
  final String residence;
  final String residencePhoneNumber;
  final String domicile;
  final String domicilePhoneNumber;
  final String mobilePhoneNumber;
  final String email;

  ProfileData({
    required this.name,
    required this.degreeType,
    required this.degree,
    required this.year,
    required this.entryType,
    required this.serialNumber,
    required this.lastEnrolmentYear,
    required this.residence,
    required this.residencePhoneNumber,
    required this.domicile,
    required this.domicilePhoneNumber,
    required this.mobilePhoneNumber,
    required this.email,
  });

  /// Whether the portal showed more than the name.
  bool get available => serialNumber.isNotEmpty || email.isNotEmpty;

  factory ProfileData.fromMap(Map<String, dynamic> map) {
    return ProfileData(
      name: map['name'] ?? '',
      degreeType: map['degreeType'] ?? '',
      degree: map['degree'] ?? '',
      year: map['year'] ?? 0,
      entryType: map['entryType'] ?? '',
      serialNumber: map['serialNumber'] ?? '',
      lastEnrolmentYear: map['lastEnrolmentYear'] ?? '',
      residence: map['residence'] ?? '',
      residencePhoneNumber: map['residencePhoneNumber'] ?? '',
      domicile: map['domicile'] ?? '',
      domicilePhoneNumber: map['domicilePhoneNumber'] ?? '',
      mobilePhoneNumber: map['mobilePhoneNumber'] ?? '',
      email: map['email'] ?? '',
    );
  }
}
