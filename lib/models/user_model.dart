import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserModel extends ChangeNotifier {
  final SharedPreferences _prefs;
  
  String? _birthDate; // YYYY/MM/DD (شمسی)
  String? _name;
  String? _gender;
  
  UserModel(this._prefs) {
    _loadUserData();
  }
  
  void _loadUserData() {
    _birthDate = _prefs.getString('birthDate');
    _name = _prefs.getString('name');
    _gender = _prefs.getString('gender');
  }
  
  String? get birthDate => _birthDate;
  String? get name => _name;
  String? get gender => _gender;
  
  bool get isUserComplete => _birthDate != null && _name != null;
  
  Future<void> setBirthDate(String date) async {
    _birthDate = date;
    await _prefs.setString('birthDate', date);
    notifyListeners();
  }
  
  Future<void> setName(String name) async {
    _name = name;
    await _prefs.setString('name', name);
    notifyListeners();
  }
  
  Future<void> setGender(String gender) async {
    _gender = gender;
    await _prefs.setString('gender', gender);
    notifyListeners();
  }
  
  Future<void> clearUserData() async {
    _birthDate = null;
    _name = null;
    _gender = null;
    await _prefs.remove('birthDate');
    await _prefs.remove('name');
    await _prefs.remove('gender');
    notifyListeners();
  }
}
