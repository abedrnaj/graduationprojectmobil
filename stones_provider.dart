import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/stone.dart';
import '../models/project.dart';
import '../data/stones_data.dart';

class StonesProvider extends ChangeNotifier {
  late List<Stone> _allStones = [];
  late List<Stone> _filteredStones = [];
  final List<Stone> _favorites = [];
  final List<Stone> _recentlyViewed = [];
  final List<Stone> _compareList = [];
  final List<Project> _projects = [];
  String _selectedCategory = 'All';
  String _selectedColor = 'All';
  String _searchQuery = '';
  String _sortBy = 'Newest';
  final List<String> _customCategories = [];

  static const String _storageKey = 'stones_catalog';
  static const String _favoritesKey = 'favorites_catalog';
  static const String _recentlyViewedKey = 'recently_viewed';
  static const String _customCategoriesKey = 'custom_categories';
  static const String _projectsKey = 'projects_catalog';

  List<Stone> get allStones => _allStones;
  List<Stone> get filteredStones => _filteredStones;
  List<Stone> get favorites => _favorites;
  List<Stone> get recentlyViewed => _recentlyViewed;
  List<Stone> get compareList => _compareList;
  List<Project> get projects => _projects;
  
  List<Stone> get mostViewedStones {
    final sorted = List<Stone>.from(_allStones);
    sorted.sort((a, b) => b.viewCount.compareTo(a.viewCount));
    return sorted.take(5).toList();
  }
  
  String get selectedCategory => _selectedCategory;
  String get selectedColor => _selectedColor;
  String get searchQuery => _searchQuery;
  String get sortBy => _sortBy;

  final List<String> defaultCategories = ['All', 'Marble', 'Granite', 'Limestone', 'Travertine'];
  List<String> get categories => [...defaultCategories, ..._customCategories];
  final List<String> colors = ['All', 'White', 'Black', 'Grey', 'Beige', 'Red', 'Blue', 'Green', 'Other'];
  final List<String> sortOptions = ['Newest', 'Name (A-Z)', 'Name (Z-A)', 'Price (Low-High)', 'Price (High-Low)', 'Rating'];
  
  // Price range filter
  double _minPrice = 0;
  double _maxPrice = 10000;
  double get minPrice => _minPrice;
  double get maxPrice => _maxPrice;

  StonesProvider() {
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final stonesJson = prefs.getString(_storageKey);
    final favoritesJson = prefs.getString(_favoritesKey);
    final recentlyViewedJson = prefs.getString(_recentlyViewedKey);
    final customCategoriesJson = prefs.getString(_customCategoriesKey);
    final projectsJson = prefs.getString(_projectsKey);

    if (stonesJson != null) {
      final List<dynamic> decoded = json.decode(stonesJson);
      _allStones = decoded.map((item) => Stone.fromJson(item)).toList();
    } else {
      _allStones = stonesData;
    }

    if (favoritesJson != null) {
      final List<dynamic> decoded = json.decode(favoritesJson);
      final favoriteIds = decoded.cast<String>();
      _favorites.clear();
      _favorites.addAll(_allStones.where((s) => favoriteIds.contains(s.id)));
    }

    if (recentlyViewedJson != null) {
      final List<dynamic> decoded = json.decode(recentlyViewedJson);
      _recentlyViewed.clear();
      _recentlyViewed.addAll(decoded.map((item) => Stone.fromJson(item)).toList());
    }

    if (customCategoriesJson != null) {
      final List<dynamic> decoded = json.decode(customCategoriesJson);
      _customCategories.clear();
      _customCategories.addAll(decoded.cast<String>());
    }

    if (projectsJson != null) {
      final List<dynamic> decoded = json.decode(projectsJson);
      _projects.clear();
      _projects.addAll(decoded.map((item) => Project.fromJson(item)).toList());
    }

    _filteredStones = List.from(_allStones);
    notifyListeners();
  }

Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    final stonesJson = json.encode(_allStones.map((s) => s.toJson()).toList());
    final favoritesJson = json.encode(_favorites.map((s) => s.id).toList());
    final recentlyViewedJson = json.encode(_recentlyViewed.map((s) => s.toJson()).toList());
    final customCategoriesJson = json.encode(_customCategories);
    final projectsJson = json.encode(_projects.map((p) => p.toJson()).toList());

    await prefs.setString(_storageKey, stonesJson);
    await prefs.setString(_favoritesKey, favoritesJson);
    await prefs.setString(_recentlyViewedKey, recentlyViewedJson);
    await prefs.setString(_customCategoriesKey, customCategoriesJson);
    await prefs.setString(_projectsKey, projectsJson);
  }

  void addCustomCategory(String category) {
    if (category.isNotEmpty && !_customCategories.contains(category)) {
      _customCategories.add(category);
      _saveData();
      notifyListeners();
    }
  }

  void removeCustomCategory(String category) {
    _customCategories.remove(category);
    if (_selectedCategory == category) {
      _selectedCategory = 'All';
      _filterStones();
    }
    _saveData();
    notifyListeners();
  }

  void addToRecentlyViewed(Stone stone) {
    // Find the stone in allStones and increment view count
    final index = _allStones.indexWhere((s) => s.id == stone.id);
    if (index != -1) {
      _allStones[index].viewCount++;
      _saveData();
    }
    
    // Remove if already exists
    _recentlyViewed.removeWhere((s) => s.id == stone.id);
    // Add to beginning
    _recentlyViewed.insert(0, stone.copyWith(viewCount: index != -1 ? _allStones[index].viewCount : stone.viewCount));
    // Keep only last 10
    if (_recentlyViewed.length > 10) {
      _recentlyViewed.removeLast();
    }
    _saveData();
    notifyListeners();
  }

  void toggleCompare(Stone stone) {
    if (_compareList.any((s) => s.id == stone.id)) {
      _compareList.removeWhere((s) => s.id == stone.id);
    } else {
      if (_compareList.length < 4) {
        _compareList.add(stone);
      }
    }
    notifyListeners();
  }

  bool isInCompareList(Stone stone) {
    return _compareList.any((s) => s.id == stone.id);
  }

  void clearCompareList() {
    _compareList.clear();
    notifyListeners();
  }

  void setSelectedCategory(String category) {
    _selectedCategory = category;
    _filterStones();
    notifyListeners();
  }

  void setSelectedColor(String color) {
    _selectedColor = color;
    _filterStones();
    notifyListeners();
  }

  void setSortBy(String sort) {
    _sortBy = sort;
    _filterStones();
    notifyListeners();
  }
  
  void setPriceRange(double min, double max) {
    _minPrice = min;
    _maxPrice = max;
    _filterStones();
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _filterStones();
    notifyListeners();
  }

  void _filterStones() {
    _filteredStones = _allStones.where((stone) {
      final categoryMatch = _selectedCategory == 'All' || stone.category == _selectedCategory;
      final colorMatch = _selectedColor == 'All' || stone.color.toLowerCase().contains(_selectedColor.toLowerCase());
      final searchMatch = _searchQuery.isEmpty ||
          stone.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          stone.description.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          stone.origin.toLowerCase().contains(_searchQuery.toLowerCase());
      final priceMatch = stone.pricePerMeter >= _minPrice && stone.pricePerMeter <= _maxPrice;

      return categoryMatch && colorMatch && searchMatch && priceMatch;
    }).toList();

    // Sorting
    if (_sortBy == 'Name (A-Z)') {
      _filteredStones.sort((a, b) => a.name.compareTo(b.name));
    } else if (_sortBy == 'Name (Z-A)') {
      _filteredStones.sort((a, b) => b.name.compareTo(a.name));
    } else if (_sortBy == 'Price (Low-High)') {
      _filteredStones.sort((a, b) => a.pricePerMeter.compareTo(b.pricePerMeter));
    } else if (_sortBy == 'Price (High-Low)') {
      _filteredStones.sort((a, b) => b.pricePerMeter.compareTo(a.pricePerMeter));
    } else if (_sortBy == 'Rating') {
      _filteredStones.sort((a, b) => b.rating.compareTo(a.rating));
    }
  }

  void toggleFavorite(Stone stone) {
    if (_favorites.any((fav) => fav.id == stone.id)) {
      _favorites.removeWhere((fav) => fav.id == stone.id);
    } else {
      _favorites.add(stone);
    }
    _saveData();
    notifyListeners();
  }

  bool isFavorite(Stone stone) {
    return _favorites.any((fav) => fav.id == stone.id);
  }

  void addStone(Stone stone) {
    _allStones.insert(0, stone);
    _filterStones();
    _saveData();
    notifyListeners();
  }

  void updateStone(Stone stone) {
    final index = _allStones.indexWhere((s) => s.id == stone.id);
    if (index != -1) {
      _allStones[index] = stone;
      _filterStones();
      _saveData();
      notifyListeners();
    }
  }

  void deleteStone(String id) {
    _allStones.removeWhere((s) => s.id == id);
    _favorites.removeWhere((s) => s.id == id);
    _recentlyViewed.removeWhere((s) => s.id == id);
    _compareList.removeWhere((s) => s.id == id);
    _filterStones();
    _saveData();
    notifyListeners();
  }
  
  void deleteMultipleStones(List<String> ids) {
    for (final id in ids) {
      _allStones.removeWhere((s) => s.id == id);
      _favorites.removeWhere((s) => s.id == id);
      _recentlyViewed.removeWhere((s) => s.id == id);
      _compareList.removeWhere((s) => s.id == id);
    }
    _filterStones();
    _saveData();
    notifyListeners();
  }
  
  void updateStoneRating(String id, double rating) {
    final index = _allStones.indexWhere((s) => s.id == id);
    if (index != -1) {
      _allStones[index] = _allStones[index].copyWith(rating: rating);
      _filterStones();
      _saveData();
      notifyListeners();
    }
  }
  
  void updateStoneNotes(String id, String notes) {
    final index = _allStones.indexWhere((s) => s.id == id);
    if (index != -1) {
      _allStones[index] = _allStones[index].copyWith(notes: notes);
      _filterStones();
      _saveData();
      notifyListeners();
    }
  }
  
  // Export all data as JSON string
  String exportData() {
    final data = {
      'stones': _allStones.map((s) => s.toJson()).toList(),
      'favorites': _favorites.map((s) => s.id).toList(),
      'recentlyViewed': _recentlyViewed.map((s) => s.toJson()).toList(),
      'customCategories': _customCategories,
      'exportDate': DateTime.now().toIso8601String(),
    };
    return json.encode(data);
  }
  
  // Import data from JSON string
  Future<bool> importData(String jsonString) async {
    try {
      final data = json.decode(jsonString);
      if (data['stones'] != null) {
        final List<dynamic> stonesList = data['stones'];
        _allStones = stonesList.map((item) => Stone.fromJson(item)).toList();
      }
      if (data['customCategories'] != null) {
        _customCategories.clear();
        _customCategories.addAll(List<String>.from(data['customCategories']));
      }
      _filteredStones = List.from(_allStones);
      await _saveData();
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  // Project Management
  void addProject(Project project) {
    _projects.insert(0, project);
    _saveData();
    notifyListeners();
  }

  void updateProject(Project project) {
    final index = _projects.indexWhere((p) => p.id == project.id);
    if (index != -1) {
      _projects[index] = project;
      _saveData();
      notifyListeners();
    }
  }

  void deleteProject(String id) {
    _projects.removeWhere((p) => p.id == id);
    _saveData();
    notifyListeners();
  }

  void addProjectItem(String projectId, ProjectItem item) {
    final index = _projects.indexWhere((p) => p.id == projectId);
    if (index != -1) {
      final updatedItems = List<ProjectItem>.from(_projects[index].items)..add(item);
      _projects[index] = _projects[index].copyWith(items: updatedItems);
      _saveData();
      notifyListeners();
    }
  }

  void removeProjectItem(String projectId, String itemId) {
    final index = _projects.indexWhere((p) => p.id == projectId);
    if (index != -1) {
      final updatedItems = List<ProjectItem>.from(_projects[index].items)
        ..removeWhere((i) => i.id == itemId);
      _projects[index] = _projects[index].copyWith(items: updatedItems);
      _saveData();
      notifyListeners();
    }
  }
}
