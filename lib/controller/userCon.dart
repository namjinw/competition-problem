import 'package:channel/model/user.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserController {

  static late SharedPreferences prefs;
  static User user = User.empty();

  static Future<void> init() async {
    prefs = await SharedPreferences.getInstance();

    await getUser(prefs);
  }

  static Future<void> getUser(SharedPreferences prefs) async {
    final name = prefs.getString('name')?? '';
    final phoneNumber = prefs.getString('phoneNumber')?? '';
    final email = prefs.getString('email')?? '';

    final newUser = User(name: name, phoneNumber: phoneNumber, email: email);
    user = newUser;
  }

  static Future<void> saveUser(SharedPreferences prefs, String name, String phoneNumber, String email) async {
    prefs.setString('name', name);
    prefs.setString('phoneNumber', phoneNumber);
    prefs.setString('email', email);
  }
}