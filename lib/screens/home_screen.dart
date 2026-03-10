import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../models/task_model.dart';
import '../services/auth_service.dart';
import 'login.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  final taskController = TextEditingController();
  final AuthService auth = AuthService();

  @override
  void initState() {
    super.initState();
    Provider.of<TaskProvider>(context, listen: false).loadTasks();
  }

  /// Fancy snackbar
  void showFancySnackBar(String message, Color color, IconData icon) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: color,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        margin: EdgeInsets.all(15),
        content: Row(
          children: [
            Icon(icon, color: Colors.white),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500
                ),
              ),
            ),
          ],
        ),
        duration: Duration(seconds: 2),
      ),
    );
  }

  /// Add Task
  void showAddDialog() {

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        title: Text("Add Task"),
        content: TextField(
          controller: taskController,
          decoration: InputDecoration(
            hintText: "Enter task",
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
        actions: [

          TextButton(
            child: Text("Add"),
            onPressed: () {

              if (taskController.text.isNotEmpty) {

                Provider.of<TaskProvider>(context, listen: false)
                    .addTask(taskController.text);

                showFancySnackBar(
                    "Task added successfully",
                    Colors.green,
                    Icons.check_circle
                );
              }

              taskController.clear();
              Navigator.pop(context);
            },
          )
        ],
      ),
    );
  }

  /// Edit Task
  void showEditDialog(Task task) {

    taskController.text = task.title;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        title: Text("Edit Task"),
        content: TextField(
          controller: taskController,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
        actions: [

          TextButton(
            child: Text("Update"),
            onPressed: () {

              task.title = taskController.text;

              Provider.of<TaskProvider>(context, listen: false)
                  .updateTask(task);

              showFancySnackBar(
                  "Task updated successfully",
                  Colors.blue,
                  Icons.edit
              );

              taskController.clear();
              Navigator.pop(context);
            },
          )
        ],
      ),
    );
  }

  /// Delete Task
  void confirmDelete(Task task) {

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        title: Text("Delete Task"),
        content: Text("Are you sure you want to delete this task?"),
        actions: [

          TextButton(
            child: Text("Cancel"),
            onPressed: () {
              Navigator.pop(context);
            },
          ),

          TextButton(
            child: Text("Delete"),
            onPressed: () {

              Provider.of<TaskProvider>(context, listen: false)
                  .deleteTask(task.id);

              Navigator.pop(context);

              showFancySnackBar(
                  "Task deleted",
                  Colors.red,
                  Icons.delete
              );
            },
          )
        ],
      ),
    );
  }

  /// Logout
  void logout() async {

    await auth.logout();

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {

    final provider = Provider.of<TaskProvider>(context);

    return Scaffold(

      /// APPBAR
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(80),
        child: AppBar(
          elevation: 0,
          centerTitle: true,
          automaticallyImplyLeading: false,

          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xff4facfe),
                  Color(0xff00c6ff),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(30),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
          ),

          title: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [

                  Container(
                    padding: EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.task_alt,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),

                  SizedBox(width: 10),

                  Text(
                    "My Todo",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),

              SizedBox(height: 2),

              Text(
                "Manage your daily tasks",
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white,
                ),
              ),
            ],
          ),

          actions: [
            IconButton(
              icon: Icon(Icons.logout, color: Colors.white),
              onPressed: logout,
            )
          ],
        ),
      ),
      /// ADD BUTTON
      floatingActionButton: FloatingActionButton(
        backgroundColor: Color(0xff4facfe),
        child: Icon(Icons.add),
        onPressed: showAddDialog,
      ),

      /// BODY
      body: provider.tasks.isEmpty

      /// EMPTY SCREEN
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            Icon(
              Icons.assignment_turned_in,
              size: 90,
              color: Colors.grey.shade400,
            ),

            SizedBox(height: 20),

            Text(
              "No Tasks Yet",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: 8),

            Text(
              "Tap + to create your first task",
              style: TextStyle(
                color: Colors.grey,
              ),
            ),
          ],
        ),
      )

      /// TASK LIST
          : ListView.builder(

        padding: EdgeInsets.symmetric(vertical: 10),

        itemCount: provider.tasks.length,

        itemBuilder: (context, index) {

          Task task = provider.tasks[index];

          return AnimatedOpacity(
            duration: Duration(milliseconds: 300),
            opacity: task.isCompleted ? 0.6 : 1,

            child: Card(
              margin: EdgeInsets.symmetric(horizontal: 15, vertical: 8),
              elevation: 6,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),

                side: BorderSide(
                  color: task.isCompleted ? Colors.green : Colors.deepPurpleAccent,
                  width: 1.5,
                ),
              ),

              child: ListTile(

                contentPadding: EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),

                leading: Transform.scale(
                  scale: 1.2,
                  child: Checkbox(
                    value: task.isCompleted,
                    activeColor: Colors.green,
                    shape: CircleBorder(),
                    onChanged: (_) {
                      provider.toggleTask(task);
                    },
                  ),
                ),

                title: Text(
                  task.title,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [

                    IconButton(
                      icon: Icon(
                        Icons.edit,
                        color: Colors.blue,
                      ),
                      onPressed: () {
                        showEditDialog(task);
                      },
                    ),

                    IconButton(
                      icon: Icon(
                        Icons.delete,
                        color: Colors.red,
                      ),
                      onPressed: () {
                        confirmDelete(task);
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}