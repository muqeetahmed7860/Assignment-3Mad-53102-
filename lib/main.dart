import 'package:flutter/material.dart';

void main() {
  runApp(SmartHomeApp());
}

/// Device model
class SmartDevice {
  String id;
  String name;
  String type; // 'Light', 'Fan', 'AC', 'Camera', ...
  String room;
  bool isOn;
  double level; // brightness (0-100) or speed for fan (0-100)
  IconData icon;

  SmartDevice({
    required this.id,
    required this.name,
    required this.type,
    required this.room,
    this.isOn = false,
    this.level = 50,
    required this.icon,
  });
}

/// Root app with ThemeData
class SmartHomeApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final base = ThemeData.light();
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Smart Home Dashboard',
      theme: base.copyWith(
        colorScheme: base.colorScheme.copyWith(
          primary: Colors.indigo.shade700,
          secondary: Colors.teal,
        ),
        primaryColor: Colors.indigo.shade700,
        scaffoldBackgroundColor: Colors.grey.shade50,
        appBarTheme: AppBarTheme(
          elevation: 0,
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
          centerTitle: true,
          titleTextStyle: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.indigo.shade700,
          ),
        ),
        cardTheme: CardThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 3,
        ),
        textTheme: base.textTheme.apply(fontFamily: 'Roboto'),
      ),
      home: DashboardScreen(),
    );
  }
}

/// Dashboard screen - shows a grid of devices
class DashboardScreen extends StatefulWidget {
  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<SmartDevice> devices = [
    SmartDevice(
      id: 'd1',
      name: 'Living Room Light',
      type: 'Light',
      room: 'Living Room',
      isOn: true,
      level: 80,
      icon: Icons.lightbulb,
    ),
    SmartDevice(
      id: 'd2',
      name: 'Bedroom Fan',
      type: 'Fan',
      room: 'Bedroom',
      isOn: false,
      level: 40,
      icon: Icons.toys,
    ),
    SmartDevice(
      id: 'd3',
      name: 'Main AC',
      type: 'AC',
      room: 'Hall',
      isOn: true,
      level: 24,
      icon: Icons.ac_unit,
    ),
    SmartDevice(
      id: 'd4',
      name: 'Front Door Cam',
      type: 'Camera',
      room: 'Entrance',
      isOn: true,
      level: 0,
      icon: Icons.videocam,
    ),
  ];

  Set<String> tappedDeviceIds = {};

  int calculateCrossAxisCount(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    if (width >= 1000) return 4;
    if (width >= 700) return 3;
    if (width >= 450) return 2;
    return 1;
  }

  void toggleDevice(SmartDevice device, bool value) {
    setState(() {
      device.isOn = value;
    });
  }

  void updateDeviceLevel(SmartDevice device, double newLevel) {
    setState(() {
      device.level = newLevel;
    });
  }

  void addDevice(SmartDevice device) {
    setState(() => devices.add(device));
  }

  void openAddDeviceDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AddDeviceDialog(onAdd: addDevice);
      },
    );
  }

  void _briefTapAnimate(String deviceId) {
    setState(() => tappedDeviceIds.add(deviceId));
    Future.delayed(Duration(milliseconds: 150), () {
      setState(() => tappedDeviceIds.remove(deviceId));
    });
  }

  @override
  Widget build(BuildContext context) {
    final crossAxisCount = calculateCrossAxisCount(context);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.menu),
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Menu pressed')),
            );
          },
        ),
        title: Text('Smart Home Dashboard'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: CircleAvatar(
              child: Icon(Icons.person, color: Colors.white),
              backgroundColor: Colors.indigo.shade700,
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Row(
                        children: [
                          Icon(Icons.house, size: 28, color: Theme.of(context).colorScheme.primary),
                          SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Home Status', style: TextStyle(fontWeight: FontWeight.w600)),
                                SizedBox(height: 4),
                                Text('${devices.where((d) => d.isOn).length} devices ON • ${devices.length} total'),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => setState(() {}),
                            icon: Icon(Icons.refresh),
                            tooltip: 'Refresh',
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            Expanded(
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.15,
                ),
                itemCount: devices.length,
                itemBuilder: (context, index) {
                  final device = devices[index];
                  final isTapped = tappedDeviceIds.contains(device.id);
                  return DeviceCard(
                    device: device,
                    isTapped: isTapped,
                    onToggle: (v) => toggleDevice(device, v),
                    onTap: () {
                      _briefTapAnimate(device.id);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (ctx) => DeviceDetailScreen(
                            device: device,
                            onLevelChanged: (lvl) => updateDeviceLevel(device, lvl),
                            onPowerToggled: (v) => toggleDevice(device, v),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add Device',
        onPressed: () => openAddDeviceDialog(context),
        child: Icon(Icons.add),
      ),
    );
  }
}

/// Device card widget
class DeviceCard extends StatefulWidget {
  final SmartDevice device;
  final VoidCallback onTap;
  final ValueChanged<bool> onToggle;
  final bool isTapped;

  const DeviceCard({
    Key? key,
    required this.device,
    required this.onTap,
    required this.onToggle,
    this.isTapped = false,
  }) : super(key: key);

  @override
  _DeviceCardState createState() => _DeviceCardState();
}

class _DeviceCardState extends State<DeviceCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: Duration(milliseconds: 140));
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.97).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
  }

  @override
  void didUpdateWidget(covariant DeviceCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isTapped && !oldWidget.isTapped) {
      _controller.forward().then((_) => _controller.reverse());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color _statusColor() {
    return widget.device.isOn ? Colors.teal.shade700 : Colors.grey.shade500;
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnim,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: widget.onTap,
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: widget.device.isOn ? Colors.teal.shade50 : Colors.grey.shade100,
                      child: Icon(widget.device.icon, color: _statusColor()),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        widget.device.name,
                        style: TextStyle(fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Switch(
                      value: widget.device.isOn,
                      onChanged: widget.onToggle,
                    )
                  ],
                ),
                Spacer(),
                Text(
                  _statusText(),
                  style: TextStyle(color: _statusColor(), fontWeight: FontWeight.w500),
                ),
                SizedBox(height: 8),
                if (widget.device.type == 'Light' || widget.device.type == 'Fan')
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${widget.device.type == 'Light' ? 'Brightness' : 'Speed'}'),
                      Text('${widget.device.level.round()}%'),
                    ],
                  )
                else
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(widget.device.room),
                      Icon(Icons.chevron_right, size: 18),
                    ],
                  )
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _statusText() {
    if (widget.device.type == 'Light') return widget.device.isOn ? 'Light is ON' : 'Light is OFF';
    if (widget.device.type == 'Fan') return widget.device.isOn ? 'Fan is ON' : 'Fan is OFF';
    if (widget.device.type == 'AC') return widget.device.isOn ? 'AC is ON' : 'AC is OFF';
    if (widget.device.type == 'Camera') return widget.device.isOn ? 'Camera Active' : 'Camera Offline';
    return widget.device.isOn ? 'Device is ON' : 'Device is OFF';
  }
}

/// Device detail screen
class DeviceDetailScreen extends StatefulWidget {
  final SmartDevice device;
  final ValueChanged<double> onLevelChanged;
  final ValueChanged<bool> onPowerToggled;

  DeviceDetailScreen({
    required this.device,
    required this.onLevelChanged,
    required this.onPowerToggled,
  });

  @override
  _DeviceDetailScreenState createState() => _DeviceDetailScreenState();
}

class _DeviceDetailScreenState extends State<DeviceDetailScreen> {
  late double currentLevel;
  late bool currentOn;

  @override
  void initState() {
    super.initState();
    currentLevel = widget.device.level;
    currentOn = widget.device.isOn;
  }

  @override
  Widget build(BuildContext context) {
    bool showSlider = widget.device.type == 'Light' || widget.device.type == 'Fan';
    return Scaffold(
      appBar: AppBar(title: Text(widget.device.name), leading: BackButton()),
      body: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          children: [
            CircleAvatar(
              radius: 56,
              backgroundColor: currentOn ? Colors.teal.shade50 : Colors.grey.shade100,
              child: Icon(widget.device.icon, size: 56, color: currentOn ? Colors.teal.shade700 : Colors.grey.shade600),
            ),
            SizedBox(height: 18),
            Text(widget.device.type, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
            SizedBox(height: 8),
            Text(
              currentOn ? '${widget.device.type} is ON' : '${widget.device.type} is OFF',
              style: TextStyle(
                color: currentOn ? Colors.teal.shade700 : Colors.grey.shade600,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Power', style: TextStyle(fontWeight: FontWeight.w600)),
                SizedBox(width: 16),
                Switch(
                  value: currentOn,
                  onChanged: (v) {
                    setState(() => currentOn = v);
                    widget.onPowerToggled(v);
                  },
                ),
              ],
            ),
            if (showSlider) ...[
              SizedBox(height: 8),
              Text(widget.device.type == 'Light' ? 'Brightness' : 'Speed', style: TextStyle(fontWeight: FontWeight.w600)),
              Slider(
                value: (currentLevel.clamp(0.0, 100.0) as double),
                min: 0,
                max: 100,
                divisions: 100,
                label: '${currentLevel.round()}%',
                onChanged: currentOn
                    ? (v) {
                  setState(() => currentLevel = v);
                  widget.onLevelChanged(v);
                }
                    : null,
              ),
            ],
            SizedBox(height: 16),
            Expanded(child: Container()),
            Row(
              children: [
                Expanded(child: Text('Room: ${widget.device.room}', style: TextStyle(fontWeight: FontWeight.w500))),
                ElevatedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.arrow_back),
                  label: Text('Back'),
                  style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                )
              ],
            )
          ],
        ),
      ),
    );
  }
}

/// Add device dialog
class AddDeviceDialog extends StatefulWidget {
  final ValueChanged<SmartDevice> onAdd;
  AddDeviceDialog({required this.onAdd});

  @override
  _AddDeviceDialogState createState() => _AddDeviceDialogState();
}

class _AddDeviceDialogState extends State<AddDeviceDialog> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _roomCtrl = TextEditingController();
  String _selectedType = 'Light';
  bool _isOn = false;

  List<String> deviceTypes = ['Light', 'Fan', 'AC', 'Camera', 'Other'];

  IconData _iconForType(String type) {
    switch (type) {
      case 'Light':
        return Icons.lightbulb;
      case 'Fan':
        return Icons.toys;
      case 'AC':
        return Icons.ac_unit;
      case 'Camera':
        return Icons.videocam;
      default:
        return Icons.device_unknown;
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final device = SmartDevice(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameCtrl.text.trim(),
      type: _selectedType,
      room: _roomCtrl.text.trim(),
      isOn: _isOn,
      level: _selectedType == 'AC' ? 24 : 50,
      icon: _iconForType(_selectedType),
    );
    widget.onAdd(device);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Add New Device'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: InputDecoration(labelText: 'Device Name', hintText: 'e.g., Kitchen Light'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter a name' : null,
              ),
              SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedType,
                items: deviceTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                onChanged: (v) => setState(() => _selectedType = v ?? 'Light'),
                decoration: InputDecoration(labelText: 'Device Type'),
              ),
              SizedBox(height: 8),
              TextFormField(
                controller: _roomCtrl,
                decoration: InputDecoration(labelText: 'Room Name', hintText: 'e.g., Bedroom'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter a room' : null,
              ),
              SizedBox(height: 10),
              SwitchListTile(
                title: Text('Status (ON by default?)'),
                value: _isOn,
                onChanged: (v) => setState(() => _isOn = v),
              )
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text('Cancel')),
        ElevatedButton(onPressed: _submit, child: Text('Add')),
      ],
    );
  }
}
