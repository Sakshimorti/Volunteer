import 'api_service.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({Key? key}) : super(key: key);

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  bool _isLoading = false;
  String? _error;
  final _formKey = GlobalKey<FormState>();
  String? _name;
  String? _email;
  List<String> _skills = [];
  TimeOfDay? _availabilityStart;
  TimeOfDay? _availabilityEnd;
  String? _location;

  final List<String> allSkills = [
    'Medical',
    'Teaching',
    'Cleaning',
    'Logistics',
    'Other',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Set Up Your Profile')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                decoration: const InputDecoration(labelText: 'Name'),
                onSaved: (val) => _name = val,
                validator:
                    (val) =>
                        val == null || val.isEmpty ? 'Enter your name' : null,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Email'),
                onSaved: (val) => _email = val,
                validator:
                    (val) =>
                        val == null || !val.contains('@')
                            ? 'Enter a valid email'
                            : null,
              ),
              const SizedBox(height: 16),
              Text('Skills', style: Theme.of(context).textTheme.subtitle1),
              Wrap(
                spacing: 8,
                children:
                    allSkills
                        .map(
                          (skill) => FilterChip(
                            label: Text(skill),
                            selected: _skills.contains(skill),
                            onSelected: (selected) {
                              setState(() {
                                if (selected) {
                                  _skills.add(skill);
                                } else {
                                  _skills.remove(skill);
                                }
                              });
                            },
                          ),
                        )
                        .toList(),
              ),
              const SizedBox(height: 16),
              ListTile(
                title: Text(
                  _availabilityStart == null
                      ? 'Select Start Time'
                      : 'Start: ${_availabilityStart!.format(context)}',
                ),
                trailing: const Icon(Icons.access_time),
                onTap: () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.now(),
                  );
                  if (picked != null)
                    setState(() => _availabilityStart = picked);
                },
              ),
              ListTile(
                title: Text(
                  _availabilityEnd == null
                      ? 'Select End Time'
                      : 'End: ${_availabilityEnd!.format(context)}',
                ),
                trailing: const Icon(Icons.access_time),
                onTap: () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.now(),
                  );
                  if (picked != null) setState(() => _availabilityEnd = picked);
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Location'),
                onSaved: (val) => _location = val,
                validator:
                    (val) =>
                        val == null || val.isEmpty
                            ? 'Enter your location'
                            : null,
              ),
              const SizedBox(height: 24),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Text(
                    _error!,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              ElevatedButton(
                onPressed:
                    _isLoading
                        ? null
                        : () async {
                          if (_formKey.currentState!.validate()) {
                            _formKey.currentState!.save();
                            setState(() {
                              _isLoading = true;
                              _error = null;
                            });
                            final success =
                                await ApiService.saveVolunteerProfile(
                                  name: _name!,
                                  email: _email!,
                                  skills: _skills,
                                  availabilityStart:
                                      _availabilityStart?.format(context) ?? '',
                                  availabilityEnd:
                                      _availabilityEnd?.format(context) ?? '',
                                  location: _location ?? '',
                                );
                            setState(() => _isLoading = false);
                            if (success) {
                              Navigator.of(context).pushReplacementNamed(
                                '/dashboard',
                                arguments: _email,
                              );
                            } else {
                              setState(
                                () =>
                                    _error =
                                        'Failed to save profile. Please try again.',
                              );
                            }
                          }
                        },
                child:
                    _isLoading
                        ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                        : const Text('Save Profile'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
