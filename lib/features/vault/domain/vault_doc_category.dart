/// Preset document categories for the Vault, grouped for the picker. Stored on
/// `vault_files.doc_category` as the enum name; users can also leave it null.
enum VaultDocCategory {
  // Identity
  aadhaar('Aadhaar', 'Identity'),
  pan('PAN', 'Identity'),
  passport('Passport', 'Identity'),
  drivingLicense('Driving License', 'Identity'),
  // Academic
  tenth('10th', 'Academic'),
  twelfth('12th', 'Academic'),
  college('College', 'Academic'),
  degree('Degree', 'Academic'),
  certificates('Certificates', 'Academic'),
  // Professional
  offerLetter('Offer Letter', 'Professional'),
  internship('Internship', 'Professional'),
  experienceLetter('Experience Letter', 'Professional'),
  salarySlip('Salary Slip', 'Professional'),
  invoice('Invoice', 'Professional'),
  // Business
  gst('GST', 'Business'),
  companyRegistration('Company Registration', 'Business'),
  trademark('Trademark', 'Business'),
  contract('Contract', 'Business'),
  // Finance
  bank('Bank', 'Finance'),
  insurance('Insurance', 'Finance'),
  investment('Investment', 'Finance'),
  // Medical
  medicalReport('Medical Report', 'Medical'),
  prescription('Prescription', 'Medical'),
  vaccination('Vaccination', 'Medical'),
  // Credentials
  apiKey('API Key', 'Credentials'),
  sshKey('SSH Key', 'Credentials'),
  envFile('Environment File', 'Credentials'),
  password('Password', 'Credentials'),
  recoveryCode('Recovery Code', 'Credentials'),
  // Notes / misc
  personalNote('Personal Note', 'Notes'),
  businessNote('Business Note', 'Notes'),
  misc('Miscellaneous', 'Miscellaneous');

  const VaultDocCategory(this.label, this.group);

  final String label;
  final String group;

  static VaultDocCategory? fromName(String? name) {
    if (name == null) return null;
    for (final c in VaultDocCategory.values) {
      if (c.name == name) return c;
    }
    return null;
  }

  /// Categories grouped by their [group] for a sectioned picker.
  static Map<String, List<VaultDocCategory>> get grouped {
    final map = <String, List<VaultDocCategory>>{};
    for (final c in VaultDocCategory.values) {
      map.putIfAbsent(c.group, () => []).add(c);
    }
    return map;
  }
}
