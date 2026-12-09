import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

const Color _adminNavy = Color(0xFF152B42);
const Color _adminBackground = Color(0xFFF3F4F8);
const Color _adminGreen = Color(0xFF119889);

class AdminDashboard extends StatefulWidget {
  final VoidCallback onLogout;

  const AdminDashboard({super.key, required this.onLogout});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int selectedIndex = 0;

  static const List<String> _items = [
    'Dashboard',
    'All Complaints',
    'Categories',
    'Departments',
    'Assign Complaints',
    'Status Management',
    'Feedback',
    'Reports',
    'Settings',
  ];

  static const List<IconData> _icons = [
    Icons.bar_chart_rounded,
    Icons.receipt_long_outlined,
    Icons.folder_outlined,
    Icons.apartment_outlined,
    Icons.push_pin_outlined,
    Icons.sync_alt_rounded,
    Icons.star_outline_rounded,
    Icons.analytics_outlined,
    Icons.settings_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final wide = constraints.maxWidth >= 750;
      return Scaffold(
        backgroundColor: _adminBackground,
        appBar: wide
            ? null
            : AppBar(
                backgroundColor: _adminNavy,
                foregroundColor: Colors.white,
                title: const Text('Campus Voice'),
              ),
        drawer: wide ? null : Drawer(child: _sidebar(inDrawer: true)),
        body: Row(
          children: [
            if (wide) _sidebar(),
            Expanded(child: _page()),
          ],
        ),
      );
    });
  }

  Widget _sidebar({bool inDrawer = false}) {
    return Container(
      width: 240,
      color: _adminNavy,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 24, 16, 4),
          child: Text('Campus Voice', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        ),
        const Padding(
          padding: EdgeInsets.only(left: 20),
          child: Text('Complaint portal', style: TextStyle(color: Colors.white70)),
        ),
        Container(
          margin: const EdgeInsets.all(13),
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(color: const Color(0xFF293E57), borderRadius: BorderRadius.circular(12)),
          child: const Row(children: [
            Icon(Icons.admin_panel_settings_outlined, color: Colors.white70, size: 18),
            SizedBox(width: 8),
            Text('Signed in as Admin', style: TextStyle(color: Colors.white, fontSize: 13)),
          ]),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 9),
            itemCount: _items.length,
            itemBuilder: (context, index) => Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: ListTile(
                selected: selectedIndex == index,
                selectedTileColor: const Color(0xFF344A63),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                leading: Icon(_icons[index], color: Colors.white70, size: 20),
                title: Text(_items[index], style: const TextStyle(color: Colors.white70, fontSize: 14)),
                onTap: () {
                  setState(() => selectedIndex = index);
                  if (inDrawer) Navigator.pop(context);
                },
              ),
            ),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.logout, color: Colors.white70),
          title: const Text('Logout', style: TextStyle(color: Colors.white70)),
          onTap: widget.onLogout,
        ),
        const SizedBox(height: 10),
      ]),
    );
  }

  Widget _page() {
    if (selectedIndex == 1) return _allComplaints();
    if (selectedIndex != 0) {
      return _placeholder(_items[selectedIndex]);
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.all(26),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Dashboard', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF202B3A))),
        const SizedBox(height: 6),
        const Text('Overview of complaints across campus.', style: TextStyle(color: Colors.blueGrey)),
        const SizedBox(height: 22),
        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance.collection('complaints').snapshots(),
          builder: (context, snapshot) {
            final docs = snapshot.data?.docs ?? [];
            final pending = docs.where((d) => d.data()['status'] == 'Pending').length;
            final progress = docs.where((d) => d.data()['status'] == 'In progress').length;
            final resolved = docs.where((d) => d.data()['status'] == 'Resolved').length;
            return LayoutBuilder(builder: (context, box) {
              final columns = box.maxWidth > 560 ? 2 : 1;
              return GridView.count(
                crossAxisCount: columns, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 16, mainAxisSpacing: 16, childAspectRatio: columns == 2 ? 2.9 : 3.5,
                children: [
                  _MetricCard(value: '${docs.length}', label: 'Total complaints', color: _adminNavy),
                  _MetricCard(value: '$pending', label: 'Pending', color: const Color(0xFFB7791F)),
                  _MetricCard(value: '$progress', label: 'In progress', color: const Color(0xFF3676B7)),
                  _MetricCard(value: '$resolved', label: 'Resolved', color: const Color(0xFF27805A)),
                ],
              );
            });
          },
        ),
        const SizedBox(height: 16),
        _chartCard('By category', const [
          ('Hostel', 1), ('Academics', 1), ('Canteen', 2), ('Transport', 1),
          ('Library', 1), ('Harassment', 1), ('Infrastructure', 1),
        ]),
        const SizedBox(height: 16),
        _chartCard('By status', const [
          ('Pending', 2), ('In progress', 3), ('Resolved', 2), ('Awaiting assignment', 1),
        ]),
      ]),
    );
  }

  Widget _allComplaints() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('complaints').orderBy('createdAt', descending: true).snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) return Center(child: Text('Could not load complaints: ${snapshot.error}'));
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final docs = snapshot.data!.docs;
        if (docs.isEmpty) return const Center(child: Text('No complaints have been submitted yet.'));
        return ListView(padding: const EdgeInsets.all(24), children: [
          const Text('All Complaints', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          ...docs.map((doc) {
            final item = doc.data();
            return Card(child: ListTile(
              title: Text(item['title'] as String? ?? 'Untitled complaint'),
              subtitle: Text('${item['category'] ?? 'Other'} • ID: ${doc.id}\n${item['details'] ?? ''}'),
              isThreeLine: true,
              trailing: Chip(label: Text(item['status'] as String? ?? 'Pending')),
            ));
          }),
        ]);
      },
    );
  }

  Widget _chartCard(String title, List<(String, int)> values) {
    final maxValue = values.map((item) => item.$2).reduce((a, b) => a > b ? a : b);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(13), border: Border.all(color: const Color(0xFFE1E5EC))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 14),
        ...values.map((item) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(children: [
            SizedBox(width: 105, child: Text(item.$1, style: const TextStyle(fontSize: 13))),
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: item.$2 / maxValue,
                  child: Container(height: 10, decoration: BoxDecoration(color: _adminGreen, borderRadius: BorderRadius.circular(8))),
                ),
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(width: 16, child: Text('${item.$2}', style: const TextStyle(color: Colors.blueGrey, fontSize: 12))),
          ]),
        )),
      ]),
    );
  }

  Widget _placeholder(String title) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Card(child: Padding(padding: const EdgeInsets.all(28), child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            const Text('Select Dashboard to return to the campus overview.'),
          ]))),
        ),
      );
}

class _MetricCard extends StatelessWidget {
  final String value;
  final String label;
  final Color color;

  const _MetricCard({required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(13), border: Border.all(color: const Color(0xFFE1E5EC))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(value, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: color)),
          Text(label, style: const TextStyle(color: Colors.blueGrey, fontSize: 13)),
        ]),
      );
}
