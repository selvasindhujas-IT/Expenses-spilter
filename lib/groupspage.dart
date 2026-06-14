import 'package:flutter/material.dart';

class GroupsPage extends StatefulWidget {
  const GroupsPage({super.key});

  @override
  State<GroupsPage> createState() => _GroupsPageState();
}

class _GroupsPageState extends State<GroupsPage> {
  List<Map<String, dynamic>> groups = [];

  void _addGroup() {
    final TextEditingController groupNameController = TextEditingController();
    final TextEditingController memberCountController = TextEditingController();
    final List<TextEditingController> memberControllers = [];

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text("Create New Group"),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: groupNameController,
                      decoration: const InputDecoration(
                        labelText: "Group Name",
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: memberCountController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: "Number of Members",
                      ),
                      onChanged: (value) {
                        int count = int.tryParse(value) ?? 0;
                        setState(() {
                          memberControllers.clear();
                          for (int i = 0; i < count; i++) {
                            memberControllers.add(TextEditingController());
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 10),
                    for (int i = 0; i < memberControllers.length; i++)
                      TextField(
                        controller: memberControllers[i],
                        decoration: InputDecoration(
                          labelText: "Member ${i + 1} Name",
                        ),
                      ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: () {
                    String groupName = groupNameController.text.trim();
                    List<String> members = memberControllers
                        .map((c) => c.text.trim())
                        .where((name) => name.isNotEmpty)
                        .toList();

                    if (groupName.isNotEmpty && members.isNotEmpty) {
                      setState(() {
                        groups.add({'name': groupName, 'members': members});
                      });
                      Navigator.pop(context);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            "Please fill group name and members list",
                          ),
                        ),
                      );
                    }
                  },
                  child: const Text("Add"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(title: const Text("Groups"), centerTitle: true),
      body: groups.isEmpty
          ? const Center(child: Text("No groups yet. Tap + to add one."))
          : ListView.builder(
              itemCount: groups.length,
              itemBuilder: (context, index) {
                final group = groups[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 3,
                  child: ListTile(
                    title: Text(
                      group['name'],
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    subtitle: Text(
                      "${group['members'].length} members: ${group['members'].join(', ')}",
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addGroup,
        child: const Icon(Icons.add),
      ),
    );
  }
}
