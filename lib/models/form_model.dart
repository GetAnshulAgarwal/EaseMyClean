class FormModel {
  final int id;
  final String name;
  final bool hasRemark;
  final List<FormFieldModel> fields;


  FormModel({
    required this.id,
    required this.name,
    required this.hasRemark,
    required this.fields,
  });


  factory FormModel.fromJson(Map<String, dynamic> json) {
    return FormModel(
      id: json['id'],
      name: json['name'],
      hasRemark: json['hasRemark'] ?? false,
      fields: (json['fields'] as List)
          .map((e) => FormFieldModel.fromJson(e))
          .toList(),
    );
  }
}


class FormFieldModel {
  final String keyName;
  final String type; // text | file
  final String label;
  final int order;
  final bool required;


  FormFieldModel({
    required this.keyName,
    required this.type,
    required this.label,
    required this.order,
    required this.required,
  });


  factory FormFieldModel.fromJson(Map<String, dynamic> json) {
    return FormFieldModel(
      keyName: json['key'],
      type: json['type'],
      label: json['label'],
      order: json['order'],
      required: json['required'],
    );
  }
}