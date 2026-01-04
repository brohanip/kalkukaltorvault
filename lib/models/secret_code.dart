class SecretCode {
  final String code;
  final bool isSet;

  SecretCode({
    required this.code,
    required this.isSet,
  });

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'isSet': isSet,
    };
  }

  factory SecretCode.fromJson(Map<String, dynamic> json) {
    return SecretCode(
      code: json['code'],
      isSet: json['isSet'],
    );
  }
} 