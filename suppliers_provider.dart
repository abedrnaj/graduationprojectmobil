import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/supplier.dart';

class SuppliersProvider extends ChangeNotifier {
  static const String _storageKey = 'suppliers_catalog';
  List<Supplier> _suppliers = [];
  List<Supplier> get suppliers => List.unmodifiable(_suppliers);
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  SuppliersProvider() {
    _loadData();
  }

  Future<void> _loadData() async {
    _isLoading = true;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    final suppliersJson = prefs.getString(_storageKey);

    if (suppliersJson != null) {
      try {
        final List<dynamic> decoded = json.decode(suppliersJson);
        _suppliers = decoded.map((item) => Supplier.fromJson(item)).toList();
      } catch (e) {
        _suppliers = _getInitialSuppliers();
      }
    } else {
      _suppliers = _getInitialSuppliers();
      await _saveData();
    }

    _isLoading = false;
    notifyListeners();
  }

  List<Supplier> _getInitialSuppliers() => [
    Supplier(
      id: 'sup1',
      name: 'Al-Mashjar Stone Co.',
      description: 'Premium marble and granite supplier with over 20 years of experience in the Palestinian market.',
      phone: '+970 2-234-5678',
      email: 'info@almashjarstone.ps',
      address: 'Hebron Industrial Zone, Palestine',
      mapUrl: 'https://maps.google.com/?q=31.5276,35.0928',
      website: 'https://almashjarstone.ps',
      stoneTypes: ['Marble', 'Granite', 'Limestone'],
      rating: 4.8,
      isFeatured: true,
    ),
    Supplier(
      id: 'sup2',
      name: 'Jerusalem Stone Gallery',
      description: 'Specialized in Israeli and imported stones for luxury projects.',
      phone: '+972 2-123-4567',
      email: 'contact@jsgstone.com',
      address: 'Jerusalem, Israel',
      mapUrl: 'https://maps.google.com/?q=31.7683,35.2137',
      website: 'https://jsgstone.com',
      stoneTypes: ['Marble', 'Travertine', 'Onyx'],
      rating: 4.6,
      isFeatured: true,
    ),
    Supplier(
      id: 'sup3',
      name: 'Mediterranean Stones',
      description: 'Direct importer of Turkish and Italian marbles.',
      phone: '+972 3-555-1234',
      email: 'sales@medstones.co.il',
      address: 'Tel Aviv Port, Israel',
      mapUrl: 'https://maps.google.com/?q=32.0853,34.7818',
      website: 'https://medstones.co.il',
      stoneTypes: ['Marble', 'Travertine', 'Limestone'],
      rating: 4.5,
      isFeatured: false,
    ),
    Supplier(
      id: 'sup4',
      name: 'Nablus Marble Factory',
      description: 'Traditional Palestinian marble with modern cutting technology.',
      phone: '+970 9-234-5678',
      email: 'info@nablusmarble.ps',
      address: 'Nablus Industrial Zone, Palestine',
      mapUrl: 'https://maps.google.com/?q=32.2251,35.2625',
      stoneTypes: ['Marble', 'Limestone'],
      rating: 4.4,
      isFeatured: false,
    ),
    Supplier(
      id: 'sup5',
      name: 'Gaza Construction Materials',
      description: 'Building materials and stones supplier serving Gaza Strip.',
      phone: '+970 8-282-1234',
      email: 'info@gazabuild.ps',
      address: 'Gaza City, Palestine',
      mapUrl: 'https://maps.google.com/?q=31.3548,34.3088',
      stoneTypes: ['Granite', 'Limestone'],
      rating: 4.2,
      isFeatured: false,
    ),
  ];

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    final suppliersJson = json.encode(_suppliers.map((s) => s.toJson()).toList());
    await prefs.setString(_storageKey, suppliersJson);
  }

  Future<void> addSupplier(Supplier supplier) async {
    _suppliers.insert(0, supplier);
    await _saveData();
    notifyListeners();
  }

  Future<void> updateSupplier(Supplier supplier) async {
    final index = _suppliers.indexWhere((s) => s.id == supplier.id);
    if (index != -1) {
      _suppliers[index] = supplier;
      await _saveData();
      notifyListeners();
    }
  }

  Future<void> deleteSupplier(String id) async {
    _suppliers.removeWhere((s) => s.id == id);
    await _saveData();
    notifyListeners();
  }

  void refresh() {
    _loadData();
  }
}
