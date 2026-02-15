class FormResponseModel {
  final int id;
  final int ticketId;
  final int formId;
  final int userId;
  final Map<String, dynamic> responses;
  final String? remark;


  FormResponseModel({
    required this.id,
    required this.ticketId,
    required this.formId,
    required this.userId,
    required this.responses,
    this.remark,
  });


  factory FormResponseModel.fromJson(Map<String, dynamic> json) {
    return FormResponseModel(
      id: json['id'],
      ticketId: json['ticketId'],
      formId: json['formId'],
      userId: json['userId'],
      responses: Map<String, dynamic>.from(json['responses'] ?? {}),
      remark: json['remark'],
    );
  }
}