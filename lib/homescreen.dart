import 'package:flutter/material.dart';
import 'package:splitsmart/groups.dart';
import 'package:splitsmart/icon.dart';
import 'package:splitsmart/theme.dart';

class Homescreen extends StatefulWidget {
  const Homescreen({super.key});

  @override
  State<Homescreen> createState() => _HomescreenState();
}

class _HomescreenState extends State<Homescreen> {
  /// 🔹 LOCAL DUMMY DATA
  final List<Map<String, dynamic>> groups = [
    {
      'id': '1',
      'name': 'Travel',
      'members': ['Sindhu', 'Aarthi'],
    },
    {
      'id': '2',
      'name': 'IV',
      'members': ['Sindhu', 'Anu', 'Arjun'],
    },
    {
      'id': '3',
      'name': 'Room Rent',
      'members': ['Sindhu', 'Priya'],
    },
  ];

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) return;
        bool? exit = await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            // backgroundColor: Colors.transparent,
            title: Text("Exit App"),
            content: Text(
              "Do you want to exit the App?",
              style: TextStyle(fontSize: 18),
            ),
            actions: [
              ElevatedButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text(
                  "No",
                  style: TextStyle(color: AppTheme.textDark),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text(
                  "Yes",
                  style: TextStyle(color: AppTheme.accentColor),
                ),
              ),
            ],
          ),
        );
        if (exit == true) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        body: Stack(
          children: [
            Positioned.fill(
              child: Image.asset('assets/bg flutter.jpg', fit: BoxFit.cover),
            ),
            SafeArea(
              child: SizedBox(
                height: MediaQuery.of(context).size.height,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(height: 10),
                      Text(
                        "Groups",
                        style: TextStyle(
                          color: AppTheme.primaryColor,
                          fontSize: 27,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 30),

                      /// 🔹 GROUP LIST UI
                      Column(
                        children: groups.map((group) {
                          return _buildGroupCard(
                            groupId: group['id'],
                            name: group['name'],
                            members: group['members'],
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: AppTheme.primaryColor,
          onPressed: () => _showAddOrEditDialog(),
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
    );
  }

  /// 🔹 GROUP CARD UI
  Widget _buildGroupCard({
    required String groupId,
    required String name,
    required List<String> members,
  }) {
    return Card(
      elevation: 6,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: AppTheme.primaryColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ListTile(
        leading: Hero(
          tag: name,
          child: CircleAvatar(
            radius: 28,
            backgroundColor: Colors.white,
            child: Icon(
              getGroupIcon(name),
              color: AppTheme.primaryColor,
              size: 30,
            ),
          ),
        ),
        title: Text(
          name,
          style: TextStyle(
            fontSize: 18,
            color: AppTheme.textLight,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          "👥 ${members.length} members: ${members.join(', ')}",
          style: const TextStyle(color: Colors.white70),
        ),
        trailing: PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert, color: Colors.white),
          onSelected: (value) {
            if (value == 'edit') {
              _showAddOrEditDialog(
                groupId: groupId,
                name: name,
                members: members,
              );
            } else if (value == 'delete') {
              setState(() {
                groups.removeWhere((g) => g['id'] == groupId);
              });
            }
          },
          itemBuilder: (_) => const [
            PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit, color: Colors.blue),
                  SizedBox(width: 10),
                  Text("Edit Group"),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, color: Colors.red),
                  SizedBox(width: 10),
                  Text("Delete Group"),
                ],
              ),
            ),
          ],
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => Groups(
                groupId: groupId,
                grpname: name,
                icon: getGroupIcon(name),
                members: members,
              ),
            ),
          );
        },
      ),
    );
  }

  /// 🔹 ADD / EDIT DIALOG UI
  void _showAddOrEditDialog({
    String? groupId,
    String? name,
    List<String>? members,
  }) {
    final nameController = TextEditingController(text: name ?? '');
    final membersController = TextEditingController(
      text: members?.join(', ') ?? '',
    );

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(groupId == null ? "Create Group" : "Edit Group"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "Group Name"),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: membersController,
              decoration: const InputDecoration(
                labelText: "Members (comma separated)",
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.trim().isEmpty) return;

              setState(() {
                if (groupId == null) {
                  groups.add({
                    'id': DateTime.now().toString(),
                    'name': nameController.text.trim(),
                    'members': membersController.text
                        .split(',')
                        .map((e) => e.trim())
                        .where((e) => e.isNotEmpty)
                        .toList(),
                  });
                } else {
                  final index = groups.indexWhere((g) => g['id'] == groupId);
                  groups[index] = {
                    'id': groupId,
                    'name': nameController.text.trim(),
                    'members': membersController.text
                        .split(',')
                        .map((e) => e.trim())
                        .where((e) => e.isNotEmpty)
                        .toList(),
                  };
                }
              });

              Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }
}
