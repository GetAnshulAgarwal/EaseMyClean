import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/ticket_provider.dart';
import '../../models/ticket_model.dart'; // Added this import to fix the error
import 'ticket_detail_screen.dart';

class TicketListScreen extends StatefulWidget {
  const TicketListScreen({super.key});

  @override
  State<TicketListScreen> createState() => _TicketListScreenState();
}

class _TicketListScreenState extends State<TicketListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TicketProvider>().fetchTickets();
    });
  }

  Future<void> _navigateToDetail(Ticket ticket) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TicketDetailScreen(ticket: ticket),
      ),
    );
    if (mounted) {
      context.read<TicketProvider>().fetchTickets();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TicketProvider>();

    // Filter tickets into two categories
    // Ongoing/Opened: Status is 'open' or 'accepted' (or has a userId assigned)
    final ongoingTickets = provider.tickets.where((t) =>
    t.status.toLowerCase() == 'open' ||
        t.status.toLowerCase() == 'accepted' ||
        t.userId != null
    ).toList();

    // Closed: Status is 'closed' or 'reject'
    final closedTickets = provider.tickets.where((t) =>
    t.status.toLowerCase() == 'closed' ||
        t.status.toLowerCase() == 'reject'
    ).toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.grey[100],
        appBar: AppBar(
          title: const Text('My Tickets', style: TextStyle(fontWeight: FontWeight.bold)),
          centerTitle: true,
          elevation: 0,
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          bottom: const TabBar(
            labelColor: Colors.blueAccent,
            unselectedLabelColor: Colors.grey,
            indicatorColor: Colors.blueAccent,
            tabs: [
              Tab(text: "ONGOING"),
              Tab(text: "CLOSED"),
            ],
          ),
        ),
        body: provider.isLoading
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
          children: [
            _buildTicketList(ongoingTickets, provider),
            _buildTicketList(closedTickets, provider),
          ],
        ),
      ),
    );
  }

  Widget _buildTicketList(List<Ticket> list, TicketProvider provider) {
    if (list.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => provider.fetchTickets(),
        child: ListView(
          children: [
            SizedBox(height: MediaQuery.of(context).size.height * 0.3),
            const Center(child: Text("No tickets found", style: TextStyle(color: Colors.grey))),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => provider.fetchTickets(),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        itemCount: list.length,
        itemBuilder: (context, index) {
          final ticket = list[index];
          final bool isClaimed = ticket.userId != null;

          return Card(
            elevation: 0.5,
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: CircleAvatar(
                backgroundColor: isClaimed ? Colors.green[50] : Colors.orange[50],
                child: Text(
                  ticket.contact.name[0].toUpperCase(),
                  style: TextStyle(
                    color: isClaimed ? Colors.green[700] : Colors.orange[700],
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              title: Text(
                ticket.contact.name,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  ticket.lastMessage,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _statusBadge(ticket),
                  const SizedBox(height: 4),
                  const Icon(Icons.arrow_forward_ios, size: 12, color: Colors.grey),
                ],
              ),
              onTap: () => _navigateToDetail(ticket),
            ),
          );
        },
      ),
    );
  }

  Widget _statusBadge(Ticket ticket) {
    // Logic: if it has a userId, show "ACCEPTED", otherwise show raw status
    final bool isClaimed = ticket.userId != null;
    final String statusLabel = isClaimed ? "ACCEPTED" : ticket.status.toUpperCase();

    final bool isGreen = isClaimed || ticket.status.toLowerCase() == 'closed';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isGreen ? Colors.green[50] : Colors.orange[50],
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: isGreen ? Colors.green : Colors.orange, width: 0.5),
      ),
      child: Text(
        statusLabel,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: isGreen ? Colors.green[700] : Colors.orange[700],
        ),
      ),
    );
  }
}