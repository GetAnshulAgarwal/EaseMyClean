class Ticket {
  final int id;
  final String status;
  final String lastMessage;
  final Contact contact;
  final WhatsApp whatsapp;
  final int? userId; // Add this line


  Ticket({
    required this.id,
    required this.status,
    required this.lastMessage,
    required this.contact,
    required this.whatsapp,
    this.userId, // Add this to constructor
  });


  factory Ticket.fromJson(Map<String, dynamic> json) {
    return Ticket(
      id: json['id'],
      status: json['status'],
      lastMessage: json['lastMessage'] ?? '',
      contact: Contact.fromJson(json['contact']),
      whatsapp: WhatsApp.fromJson(json['whatsapp']),
      userId: json['userId'], // Map it from the JSON response
    );
  }

  bool get isAccepted => status == 'open' || status == 'accepted';
}


class Contact {
  final String name;
  final String number;


  Contact({required this.name, required this.number});


  factory Contact.fromJson(Map<String, dynamic> json) {
    return Contact(
      name: json['name'],
      number: json['number'],
    );
  }
}


class WhatsApp {
  final String name;


  WhatsApp({required this.name});


  factory WhatsApp.fromJson(Map<String, dynamic> json) {
    return WhatsApp(name: json['name']);
  }
}