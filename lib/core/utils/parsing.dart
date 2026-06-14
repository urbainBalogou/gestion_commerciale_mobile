double asDouble(dynamic value) {
  if (value == null) {
    return 0;
  }

  if (value is num) {
    return value.toDouble();
  }

  return double.tryParse(value.toString()) ?? 0;
}

int asInt(dynamic value) {
  if (value == null) {
    return 0;
  }

  if (value is num) {
    return value.toInt();
  }

  return int.tryParse(value.toString()) ?? asDouble(value).toInt();
}

bool asBool(dynamic value) {
  if (value is bool) {
    return value;
  }

  final text = value?.toString().toLowerCase();
  return text == '1' || text == 'true';
}

DateTime? asDateTime(dynamic value) {
  if (value == null || value.toString().isEmpty) {
    return null;
  }

  return DateTime.tryParse(value.toString());
}

String asString(dynamic value) => value?.toString() ?? '';
