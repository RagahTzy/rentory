// lib/presentation/admin/vendor_mock_data.dart
import '../../data/models/vendor.dart';

// Mock data function
List<Vendor> getAllVendorsMock() {
  // Import from vendor_mock.dart
  return getAllVendorsFromMock();
}

List<Vendor> getAllVendorsFromMock() {
  // This will be populated from vendor_mock.dart
  // For now return empty list - in real app, import from vendor_mock.dart
  return [];
}