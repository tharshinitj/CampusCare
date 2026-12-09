import 'complaint_service.dart';
import 'package:flutter/material.dart';

const Color navy = Color(0xFF172B43);
const Color pageBackground = Color(0xFFF3F4F8);
const Color green = Color(0xFF119889);

class CampusCareDashboard extends StatefulWidget {
  final String role;
  final VoidCallback onLogout;

  const CampusCareDashboard({
    super.key,
    required this.role,
    required this.onLogout,
  });

  @override
  State<CampusCareDashboard> createState() =>
      _CampusCareDashboardState();
}

class _CampusCareDashboardState extends State<CampusCareDashboard> {
  int selectedIndex = 0;
  final _titleController = TextEditingController();
  final _detailsController = TextEditingController();
  final _locationController = TextEditingController();
  final _trackIdController = TextEditingController();
  String _category = 'Hostel';
  bool _isSubmittingComplaint = false;
  final List<Map<String, dynamic>> _submittedComplaints = [];
  Map<String, dynamic>? _trackedComplaint;

  @override
  void dispose() {
    _locationController.dispose();
    _titleController.dispose();
    _detailsController.dispose();
    _trackIdController.dispose();
    super.dispose();
  }

  
Future<void> _submitComplaint() async {
  final title = _titleController.text.trim();
  final details = _detailsController.text.trim();
  final location = _locationController.text.trim();

  if (title.isEmpty || details.isEmpty || location.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Please fill in all required fields.'),
      ),
    );
    return;
  }

  setState(() => _isSubmittingComplaint = true);

  try {
    final complaintId = await ComplaintService().submitComplaint(
      title: title,
      category: _category,
      location: location,
      description: details,
      isAnonymous: true,
    );

    if (!mounted) return;

    setState(() {
      _submittedComplaints.insert(0, {
        'complaintId': complaintId,
        'title': title,
        'category': _category,
        'location': location,
        'details': details,
        'status': 'Pending',
        'createdAt': DateTime.now(),
      });

      _titleController.clear();
      _detailsController.clear();
      _locationController.clear();

      selectedIndex = 2;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Complaint submitted! Your ID: $complaintId'),
      ),
    );
  } catch (error) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not submit complaint: $error'),
        ),
      );
    }
  } finally {
    if (mounted) {
      setState(() => _isSubmittingComplaint = false);
    }
  }
}

  final List<String> menuItems = [
    'Home',
    'Submit Anonymous Complaint',
    'My Complaints',
    'Track Complaint',
    'Complaint History',
    'Feedback',
  ];

  final List<IconData> menuIcons = [
    Icons.home,
    Icons.note_add,
    Icons.folder,
    Icons.search,
    Icons.history,
    Icons.star,
  ];

  void selectPage(int index) {
    setState(() {
      selectedIndex = index;
    });
    Navigator.popUntil(context, (route) => route.isFirst);
  }

 
Widget buildSidebar({bool inDrawer = false}) {
  return Container(
    width: 305,

    decoration: const BoxDecoration(
      color: Color(0xFF152B42),
    ),

    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // LOGO
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 25, 16, 20),
          child: Row(
            children: [
              Container(
                height: 43,
                width: 43,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.school_rounded,
                  color: Colors.white,
                  size: 27,
                ),
              ),

              const SizedBox(width: 12),

              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Campus Voice',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Complaint portal',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // USER PROFILE
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 14),
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.12),
            ),
          ),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 20,
                backgroundColor: Colors.white,
                child: Icon(
                  Icons.person,
                  color: Color(0xFF49308E),
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome Student',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      'Signed in as ${widget.role}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 28),

        const Padding(
          padding: EdgeInsets.only(left: 22, bottom: 12),
          child: Text(
            'MAIN MENU',
            style: TextStyle(
              color: Colors.white54,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),
        ),

        // MENU ITEMS
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: menuItems.length,

            itemBuilder: (context, index) {
              final selected = selectedIndex == index;

              return Padding(
                padding: const EdgeInsets.only(bottom: 7),

                child: InkWell(
                  borderRadius: BorderRadius.circular(13),

                  onTap: () {
                    setState(() => selectedIndex = index);

                    if (inDrawer) {
                      Navigator.pop(context);
                    }
                  },

                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),

                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),

                    decoration: BoxDecoration(
                      color: selected ? const Color(0xFF34485D) : Colors.transparent,

                      borderRadius: BorderRadius.circular(13),

                      boxShadow: const [],
                    ),

                    child: Row(
                      children: [
                        Icon(
                          menuIcons[index],
                          color: Colors.white,
                          size: 21,
                        ),

                        const SizedBox(width: 13),

                        Expanded(
                          child: Text(
                            menuItems[index],
                            style: TextStyle(
                              color: Colors.white,
                            fontSize: 16,
                              fontWeight: selected
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                            ),
                          ),
                        ),

                        if (selected)
                          const Icon(
                            Icons.arrow_forward_ios_rounded,
                            color: Colors.white,
                            size: 13,
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        // LOGOUT
        Padding(
          padding: const EdgeInsets.all(14),
          child: InkWell(
            onTap: widget.onLogout,
            borderRadius: BorderRadius.circular(12),

            child: Container(
              padding: const EdgeInsets.all(14),

              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(12),
              ),

              child: const Row(
                children: [
                  Icon(
                    Icons.logout_rounded,
                    color: Colors.white,
                  ),
                  SizedBox(width: 12),
                  Text(
                    'Logout',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 750;

        return Scaffold(
          backgroundColor: pageBackground,
          appBar: isWide
              ? null
              : AppBar(
                  backgroundColor: navy,
                  foregroundColor: Colors.white,
            title: const Text('Campus Voice'),
                ),
          drawer: isWide
              ? null
              : Drawer(
                  child: buildSidebar(inDrawer: true),
                ),
          body: Row(
            children: [
              if (isWide) buildSidebar(),
              Expanded(
                child: _buildSelectedPage(),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSelectedPage() {
    switch (selectedIndex) {
      case 0:
        return _buildHome();
      case 1:
        return _buildSubmitComplaint();
      case 2:
        return _buildMyComplaints();
      case 3:
        return _buildTrackComplaint();
      case 4:
        return _buildComplaintHistory();
      case 5:
        return _simplePage('Feedback',
            'Share your feedback about CampusCare.');
      default:
        return _buildHome();
    }
  }

  Widget _buildHome() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Welcome back',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFF202B3A),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Your complaints are anonymous to other students.',
            style: TextStyle(color: Colors.blueGrey, fontSize: 14),
          ),
          const SizedBox(height: 24),

          // Complaint summary cards
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth > 650 ? 2 : 1;
              return GridView.count(
                crossAxisCount: columns,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: columns == 2 ? 2.5 : 3.0,
                children: const [
                  SummaryCard(
                    number: '4',
                    label: 'My complaints',
                    color: Color(0xFF172B43),
                  ),
                  SummaryCard(
                    number: '2',
                    label: 'Open',
                    color: Color(0xFF3676B7),
                  ),
                  SummaryCard(
                    number: '2',
                    label: 'Resolved',
                    color: Color(0xFF23956E),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),

          // Recent activity
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: const Color(0xFFE6E8EC)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Recent activity',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 18),
                if (MediaQuery.of(context).size.width > 600)
                  _activityTable()
                else
                  _activityList(),
                const SizedBox(height: 18),
                ElevatedButton.icon(
                  onPressed: () {
                    setState(() => selectedIndex = 1);
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Submit a complaint'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 15,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _activityTable() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columnSpacing: 28,
        headingTextStyle: const TextStyle(
          color: Colors.blueGrey,
          fontWeight: FontWeight.bold,
        ),
        columns: const [
          DataColumn(label: Text('ID')),
          DataColumn(label: Text('Complaint')),
          DataColumn(label: Text('Status')),
        ],
        rows: const [
          DataRow(cells: [
            DataCell(Text('CMP-1042')),
            DataCell(Text('Water leakage in Block B corridor')),
            DataCell(StatusBadge('Pending')),
          ]),
          DataRow(cells: [
            DataCell(Text('CMP-1041')),
            DataCell(Text('Wi-Fi drops in the central library')),
            DataCell(StatusBadge('In progress')),
          ]),
          DataRow(cells: [
            DataCell(Text('CMP-1036')),
            DataCell(Text('Late bus on route 4 every morning')),
            DataCell(StatusBadge('Resolved')),
          ]),
        ],
      ),
    );
  }

  Widget _activityList() {
    return const Column(
      children: [
        ActivityTile(
          id: 'CMP-1042',
          complaint: 'Water leakage in Block B corridor',
          status: 'Pending',
        ),
        ActivityTile(
          id: 'CMP-1041',
          complaint: 'Wi-Fi drops in the central library',
          status: 'In progress',
        ),
        ActivityTile(
          id: 'CMP-1036',
          complaint: 'Late bus on route 4 every morning',
          status: 'Resolved',
        ),
      ],
    );
  }

  Widget _buildSubmitComplaint() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(26),
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Submit Anonymous Complaint', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Your name and account details are not included with the complaint.', style: TextStyle(color: Colors.blueGrey)),
          const SizedBox(height: 24),
          const Text('Title'),
          const SizedBox(height: 8),
          TextField(controller: _titleController, decoration: const InputDecoration(hintText: 'Short summary', border: OutlineInputBorder())),
          const SizedBox(height: 18),
          const Text('Category'),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: _category,
            decoration: const InputDecoration(border: OutlineInputBorder()),
            items: ['Hostel', 'Academics', 'Canteen', 'Transport', 'Library', 'Infrastructure', 'Other']
                .map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
            onChanged: (value) { if (value != null) setState(() => _category = value); },
          ),
          const SizedBox(height: 18),
          const SizedBox(height: 18),
const Text('Location'),
const SizedBox(height: 8),
TextField(
  controller: _locationController,
  decoration: const InputDecoration(
    hintText: 'Example: Hostel Block A, Room 205',
    border: OutlineInputBorder(),
    prefixIcon: Icon(Icons.location_on_outlined),
  ),
),
const SizedBox(height: 18),
          const Text('Details'),
          const SizedBox(height: 8),
          TextField(controller: _detailsController, maxLines: 5, decoration: const InputDecoration(hintText: 'What happened, where and when?', border: OutlineInputBorder())),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _isSubmittingComplaint ? null : _submitComplaint,
            style: ElevatedButton.styleFrom(backgroundColor: green, foregroundColor: Colors.white, padding: const EdgeInsets.all(16)),
            child: _isSubmittingComplaint
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Text('Submit complaint'),
          ),
        ]),
      ),
    );
  }

  Widget _buildComplaintHistory() => _buildComplaintTable(history: true);

  Widget _buildMyComplaints() => _buildComplaintTable(history: false);

  Widget _buildComplaintTable({required bool history}) {
    final complaints = history
        ? _submittedComplaints
        : _submittedComplaints.where((item) => item['status'] != 'Resolved').toList();
    final title = history ? 'Complaint history' : 'My complaints';
    final subtitle = history ? 'All complaints you have filed.' : 'Everything you filed that is still open.';

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(38, 36, 24, 28),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: Color(0xFF14273E))),
        const SizedBox(height: 8),
        Text(subtitle, style: const TextStyle(fontSize: 18, color: Color(0xFF64748B))),
        const SizedBox(height: 28),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 8),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), border: Border.all(color: const Color(0xFFD9E1EB))),
          child: complaints.isEmpty
              ? const Padding(padding: EdgeInsets.all(28), child: Center(child: Text('No submitted complaints yet.')))
              : LayoutBuilder(builder: (context, constraints) {
                  if (constraints.maxWidth < 680) {
                    return Column(children: complaints.map((item) => ListTile(
                      contentPadding: const EdgeInsets.symmetric(vertical: 6),
                      title: Text(item['title'] as String),
                      subtitle: Text('${item['complaintId']} • ${item['category']} · ${_filedDate(item)}'),
                      trailing: StatusBadge(item['status'] as String),
                      onTap: () => _openTrack(item),
                    )).toList());
                  }
                  return Column(children: [
                    Padding(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10), child: Row(children: [
                      const SizedBox(width: 168, child: Text('ID', style: TextStyle(color: Color(0xFF64748B)))),
                      const Expanded(flex: 4, child: Text('Complaint', style: TextStyle(color: Color(0xFF64748B)))),
                      if (!history) const Expanded(flex: 1, child: Text('Category', style: TextStyle(color: Color(0xFF64748B)))),
                      if (history) const SizedBox(width: 120, child: Text('Filed', style: TextStyle(color: Color(0xFF64748B)))),
                      SizedBox(width: history ? 150 : 280, child: const Text('Status', style: TextStyle(color: Color(0xFF64748B)))),
                    ])),
                    const Divider(height: 1, color: Color(0xFFD9E1EB)),
                    for (final item in complaints) ...[
                      SizedBox(height: 76, child: Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Row(children: [
                        SizedBox(width: 168, child: Text(item['complaintId'] as String)),
                        Expanded(flex: 4, child: Text(item['title'] as String)),
                        if (!history) Expanded(flex: 1, child: Text(item['category'] as String)),
                        if (history) SizedBox(width: 120, child: Text(_filedDate(item))),
                        SizedBox(width: history ? 150 : 280, child: Row(children: [
                          StatusBadge(item['status'] as String),
                          if (!history) ...[
                            const Spacer(),
                            OutlinedButton(onPressed: () => _openTrack(item), style: OutlinedButton.styleFrom(foregroundColor: green, side: const BorderSide(color: green), padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))), child: const Text('Track')),
                          ],
                        ])),
                      ]))),
                      const Divider(height: 1, color: Color(0xFFD9E1EB)),
                    ],
                  ]);
                }),
        ),
      ]),
    );
  }

  String _filedDate(Map<String, dynamic> item) {
    final date = item['createdAt'] as DateTime?;
    if (date == null) return 'Just now';
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${date.day} ${months[date.month - 1]}';
  }

  void _openTrack(Map<String, dynamic> item) {
    setState(() {
      _trackedComplaint = item;
      _trackIdController.text = item['complaintId'] as String;
      selectedIndex = 3;
    });
  }

  Widget _buildTrackComplaint() {
    return SingleChildScrollView(padding: const EdgeInsets.fromLTRB(38, 36, 24, 28), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Track complaint', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: Color(0xFF14273E))),
      const SizedBox(height: 8),
      const Text('Enter your complaint ID to see its progress.', style: TextStyle(fontSize: 18, color: Color(0xFF64748B))),
      const SizedBox(height: 28),
      Container(width: double.infinity, constraints: const BoxConstraints(maxWidth: 800), padding: const EdgeInsets.all(22), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), border: Border.all(color: const Color(0xFFD9E1EB))), child: Column(children: [
        Row(children: [
          Expanded(child: TextField(controller: _trackIdController, decoration: const InputDecoration(hintText: 'e.g. CC-...', border: OutlineInputBorder()), onChanged: (_) => setState(() => _trackedComplaint = null))),
          const SizedBox(width: 12),
          OutlinedButton(onPressed: () {
            final id = _trackIdController.text.trim().toLowerCase();
            final matches = _submittedComplaints.where((item) => (item['complaintId'] as String).toLowerCase() == id);
            setState(() => _trackedComplaint = matches.isEmpty ? null : matches.first);
          }, style: OutlinedButton.styleFrom(foregroundColor: green, side: const BorderSide(color: green), padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))), child: const Text('Track')),
        ]),
        if (_trackIdController.text.isNotEmpty) ...[
          const SizedBox(height: 20),
          if (_trackedComplaint == null)
            const Align(alignment: Alignment.centerLeft, child: Text('No submitted complaint found with that ID.'))
          else
            Container(width: double.infinity, padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(10)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_trackedComplaint!['title'] as String, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 10),
              Text('ID: ${_trackedComplaint!['complaintId']}  •  Category: ${_trackedComplaint!['category']}'),
              const SizedBox(height: 10),
              StatusBadge(_trackedComplaint!['status'] as String),
            ])),
        ],
      ])),
    ]));
  }

  Widget _simplePage(String title, String description) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(description),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SummaryCard extends StatelessWidget {
  final String number;
  final String label;
  final Color color;

  const SummaryCard({
    super.key,
    required this.number,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            number,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: const TextStyle(color: Colors.blueGrey),
          ),
        ],
      ),
    );
  }
}

class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge(this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    Color background;
    Color foreground;

    switch (status) {
      case 'Pending':
        background = const Color(0xFFFFF1D5);
        foreground = const Color(0xFF9A6A14);
        break;
      case 'In progress':
        background = const Color(0xFFE0ECFC);
        foreground = const Color(0xFF32699D);
        break;
      default:
        background = const Color(0xFFDDF4E8);
        foreground = const Color(0xFF27805A);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: foreground,
          fontSize: 12,
        ),
      ),
    );
  }
}

class ActivityTile extends StatelessWidget {
  final String id;
  final String complaint;
  final String status;

  const ActivityTile({
    super.key,
    required this.id,
    required this.complaint,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        complaint,
        style: const TextStyle(fontSize: 13),
      ),
      subtitle: Text(id),
      trailing: StatusBadge(status),
    );
  }
}
