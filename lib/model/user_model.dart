class UserData {
  final int UserId;
  final String FullName;
  final String NIM;
  final UserRole Role;
  final UserClass Kelas;

  UserData({
    required this.UserId,
    required this.FullName,
    required this.NIM,
    required this.Role,
    required this.Kelas,
  });

  // Konversi JSON dari API menjadi objek UserData
  factory UserData.fromJson(Map<String, dynamic> json) => UserData(
        UserId: json['id'],     
        FullName: json['name'],
        NIM: json['username'],
        Role: UserRole.fromJson(json['role']),
        Kelas: UserClass.fromJson(json['class']),
      );
}

class UserRole {
  final int Id;
  final String RoleName;

  UserRole({required this.Id, required this.RoleName});

  // Konversi JSON menjadi objek UserRole
  factory UserRole.fromJson(Map<String, dynamic> json) =>
      UserRole(Id: json['id'], RoleName: json['name']); // key API: 'id' (huruf kecil)
}

class UserClass {
  final int Id;
  final String ClassName;

  UserClass({required this.Id, required this.ClassName});

  factory UserClass.fromJson(Map<String, dynamic> json) =>
      UserClass(Id: json['id'], ClassName: json['name']);
}