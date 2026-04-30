class Validators {
  Validators._();

  static String? email(String? value) {
    if (value == null || value.isEmpty) return '请输入邮箱';
    final regex = RegExp(r'^[\w\-.]+@([\w-]+\.)+[\w-]{2,}$');
    if (!regex.hasMatch(value)) return '请输入有效的邮箱地址';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return '请输入密码';
    if (value.length < 6) return '密码至少6位';
    return null;
  }

  static String? nickname(String? value) {
    if (value == null || value.isEmpty) return '请输入昵称';
    if (value.length < 2) return '昵称至少2个字符';
    if (value.length > 20) return '昵称最多20个字符';
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) return '请确认密码';
    if (value != password) return '两次密码不一致';
    return null;
  }
}
