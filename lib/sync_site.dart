// lib/sync_site.dart

// Represents the data for a single synchronization site, including credentials.
class SyncSite {final String facilityName;
final String region;
final String district;
final String installType;
final String syncUsername;
final String? syncPassword;      // New field
final String? dropboxEmail;
final String? dropboxPassword;   // New field
final String? ownCloudEmail;
final String? ownCloudPassword;  // New field

SyncSite({
  required this.facilityName,
  required this.region,
  required this.district,
  required this.installType,
  required this.syncUsername,
  this.syncPassword,
  this.dropboxEmail,
  this.dropboxPassword,
  this.ownCloudEmail,
  this.ownCloudPassword,
});

// Factory constructor to create a SyncSite object from a CSV row.
factory SyncSite.fromCsvRow(List<dynamic> row) {
  // Helper to get a string value, returns null if it's empty or invalid.
  String? _getNullableString(dynamic value) {
    final str = value.toString();
    return str.isEmpty ? null : str;
  }

  return SyncSite(
    // --- Column Mappings ---
    facilityName:   _getNullableString(row[0]) ?? 'N/A', // Column 0
    region:         _getNullableString(row[1]) ?? 'N/A', // Column 1
    district:       _getNullableString(row[2]) ?? 'N/A', // Column 2
    installType:    _getNullableString(row[7]) ?? 'N/A', // Column 7
    syncUsername:   _getNullableString(row[10]) ?? 'N/A',// Column 10
    syncPassword:   _getNullableString(row[11]),          // Column 11: Sync Password
    dropboxEmail:   _getNullableString(row[12]),          // Column 12: Dropbox email
    dropboxPassword:_getNullableString(row[13]),          // Column 13: Dropbox Password
    ownCloudEmail:  _getNullableString(row[14]),          // Column 14: ownCloud Email/username
    ownCloudPassword:_getNullableString(row[15]),          // Column 15: ownCloud Password
  );
}
}
