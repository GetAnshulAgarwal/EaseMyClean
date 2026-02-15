import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/ticket_model.dart';
import '../../providers/ticket_provider.dart';
import '../form/dynamic_form_screen.dart';

class TicketDetailScreen extends StatefulWidget {
  final Ticket ticket;
  const TicketDetailScreen({super.key, required this.ticket});

  @override
  State<TicketDetailScreen> createState() => _TicketDetailScreenState();
}

class _TicketDetailScreenState extends State<TicketDetailScreen> {
  bool isProcessing = false;
  late Ticket currentTicket;

  @override
  void initState() {
    super.initState();
    currentTicket = widget.ticket;
  }

  bool get _isAssignedToMe {
    // We treat it as 'accepted' if the status is open but it has a userId assigned
    // (You might want to compare this against the actual logged-in User ID)
    return currentTicket.userId != null;
  }

  void _navigateToForm() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DynamicFormScreen(ticketId: currentTicket.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    final bool isAccepted = _isAssignedToMe;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Ticket Details', style: TextStyle(fontWeight: FontWeight.w600)),
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Customer Header Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.blueGrey[50],
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          radius: 24,
                          backgroundColor: Colors.blueAccent,
                          child: Icon(Icons.person, color: Colors.white),
                        ),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Customer ID: #${currentTicket.id}",
                              style: const TextStyle(color: Colors.grey, fontSize: 12),
                            ),
                            const Text(
                              "Customer Message",
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Status Indicator
                  Row(
                    children: [
                      Icon(Icons.circle, size: 12, color: isAccepted ? Colors.green : Colors.orange),
                      const SizedBox(width: 8),
                      Text(
                        "STATUS: ${currentTicket.status.toUpperCase()}",
                        style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.1),
                      ),
                    ],
                  ),
                  const Divider(height: 32),

                  // Message Content
                  const Text(
                    "DESCRIPTION",
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    currentTicket.lastMessage,
                    style: const TextStyle(fontSize: 16, height: 1.5, color: Colors.black87),
                  ),
                ],
              ),
            ),
          ),

          // Action Bottom Bar
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  // Fixed the .withOpacity deprecation notice here
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                )
              ],
            ),
            child: SafeArea(
              child: isAccepted ? _buildAcceptedAction() : _buildPendingActions(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAcceptedAction() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          // Fixed: Changed 'height' to 'minimumSize'
          minimumSize: const Size.fromHeight(54),
          backgroundColor: Colors.blueAccent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onPressed: _navigateToForm,
        child: const Text("OPEN SUBMISSION FORM", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
      ),
    );
  }

  Widget _buildPendingActions() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              // Fixed: Changed 'height' to 'minimumSize'
              minimumSize: const Size.fromHeight(54),
              foregroundColor: Colors.red,
              side: const BorderSide(color: Colors.red),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: isProcessing ? null : _handleReject,
            child: const Text("REJECT"),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              // Fixed: Changed 'height' to 'minimumSize'
              minimumSize: const Size.fromHeight(54),
              backgroundColor: Colors.green,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: isProcessing ? null : _handleAccept,
            child: isProcessing
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Text("ACCEPT TICKET", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
          ),
        ),
      ],
    );
  }

  Future<void> _handleAccept() async {
    setState(() => isProcessing = true);
    try {
      final updated = await context.read<TicketProvider>().updateStatus(currentTicket.id, 'accepted');
      if (!mounted) return;
      setState(() => currentTicket = updated);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ticket Accepted')));
      _navigateToForm();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => isProcessing = false);
    }
  }

  Future<void> _handleReject() async {
    setState(() => isProcessing = true);
    try {
      await context.read<TicketProvider>().updateStatus(currentTicket.id, 'reject');
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => isProcessing = false);
    }
  }
}