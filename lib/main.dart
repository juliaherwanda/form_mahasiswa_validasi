import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Form Mahasiswa Validasi',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const FormMahasiswaPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class FormMahasiswaPage extends StatefulWidget {
  const FormMahasiswaPage({super.key});

  @override
  State<FormMahasiswaPage> createState() => _FormMahasiswaPageState();
}

class _FormMahasiswaPageState extends State<FormMahasiswaPage> {
  int _currentStep = 0;
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _namaController = TextEditingController();
  final _emailController = TextEditingController();
  final _nomorHPController = TextEditingController();

  // Data form
  String? _selectedJurusan;
  double _semester = 1;
  final Map<String, bool> _hobi = {
    'Membaca': false,
    'Olahraga': false,
    'Musik': false,
    'Gaming': false,
    'Traveling': false,
  };
  bool _persetujuan = false;

  final List<String> _jurusanList = [
    'Teknik Informatika',
    'Sistem Informasi',
    'Teknik Elektro',
    'Teknik Mesin',
    'Manajemen',
    'Akuntansi',
  ];

  @override
  void dispose() {
    _namaController.dispose();
    _emailController.dispose();
    _nomorHPController.dispose();
    super.dispose();
  }

  String? _validateNama(String? value) {
    if (value == null || value.isEmpty) {
      return 'Nama tidak boleh kosong';
    }
    if (value.length < 3) {
      return 'Nama minimal 3 karakter';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email tidak boleh kosong';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Format email tidak valid';
    }
    return null;
  }

  String? _validateNomorHP(String? value) {
    if (value == null || value.isEmpty) {
      return 'Nomor HP tidak boleh kosong';
    }
    final phoneRegex = RegExp(r'^[0-9]{10,13}$');
    if (!phoneRegex.hasMatch(value)) {
      return 'Nomor HP harus 10-13 digit angka';
    }
    return null;
  }

  String? _validateJurusan() {
    if (_selectedJurusan == null) {
      return 'Pilih jurusan terlebih dahulu';
    }
    return null;
  }

  String? _validateHobi() {
    if (!_hobi.containsValue(true)) {
      return 'Pilih minimal satu hobi';
    }
    return null;
  }

  String? _validatePersetujuan() {
    if (!_persetujuan) {
      return 'Anda harus menyetujui syarat dan ketentuan';
    }
    return null;
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final selectedHobi = _hobi.entries
          .where((entry) => entry.value)
          .map((entry) => entry.key)
          .toList();

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Data Mahasiswa'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Nama: ${_namaController.text}'),
                const SizedBox(height: 8),
                Text('Email: ${_emailController.text}'),
                const SizedBox(height: 8),
                Text('Nomor HP: ${_nomorHPController.text}'),
                const SizedBox(height: 8),
                Text('Jurusan: $_selectedJurusan'),
                const SizedBox(height: 8),
                Text('Semester: ${_semester.toInt()}'),
                const SizedBox(height: 8),
                Text('Hobi: ${selectedHobi.join(", ")}'),
                const SizedBox(height: 8),
                Text('Persetujuan: ${_persetujuan ? "Ya" : "Tidak"}'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Form Mahasiswa Validasi'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Form(
        key: _formKey,
        child: Stepper(
          currentStep: _currentStep,
          onStepContinue: () {
            if (_currentStep == 0) {
              // Validasi Step 1
              if (_namaController.text.isEmpty ||
                  _emailController.text.isEmpty ||
                  _nomorHPController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Lengkapi data pribadi terlebih dahulu'),
                  ),
                );
                return;
              }
              if (_validateNama(_namaController.text) != null ||
                  _validateEmail(_emailController.text) != null ||
                  _validateNomorHP(_nomorHPController.text) != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Perbaiki data yang tidak valid'),
                  ),
                );
                return;
              }
            } else if (_currentStep == 1) {
              // Validasi Step 2
              if (_selectedJurusan == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Pilih jurusan terlebih dahulu'),
                  ),
                );
                return;
              }
            }

            if (_currentStep < 2) {
              setState(() {
                _currentStep += 1;
              });
            } else {
              _submitForm();
            }
          },
          onStepCancel: () {
            if (_currentStep > 0) {
              setState(() {
                _currentStep -= 1;
              });
            }
          },
          controlsBuilder: (context, details) {
            return Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Row(
                children: [
                  ElevatedButton(
                    onPressed: details.onStepContinue,
                    child: Text(_currentStep == 2 ? 'Submit' : 'Lanjut'),
                  ),
                  const SizedBox(width: 12),
                  if (_currentStep > 0)
                    TextButton(
                      onPressed: details.onStepCancel,
                      child: const Text('Kembali'),
                    ),
                ],
              ),
            );
          },
          steps: [
            // Step 1: Data Pribadi
            Step(
              title: const Text('Data Pribadi'),
              isActive: _currentStep >= 0,
              state: _currentStep > 0 ? StepState.complete : StepState.indexed,
              content: Column(
                children: [
                  TextFormField(
                    controller: _namaController,
                    decoration: const InputDecoration(
                      labelText: 'Nama Lengkap',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person),
                    ),
                    validator: _validateNama,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.email),
                    ),
                    keyboardType: TextInputType.emailAddress,
                    validator: _validateEmail,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _nomorHPController,
                    decoration: const InputDecoration(
                      labelText: 'Nomor HP',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.phone),
                    ),
                    keyboardType: TextInputType.phone,
                    validator: _validateNomorHP,
                  ),
                ],
              ),
            ),
            // Step 2: Data Akademik
            Step(
              title: const Text('Data Akademik'),
              isActive: _currentStep >= 1,
              state: _currentStep > 1 ? StepState.complete : StepState.indexed,
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButtonFormField<String>(
                    value: _selectedJurusan,
                    decoration: const InputDecoration(
                      labelText: 'Jurusan',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.school),
                    ),
                    items: _jurusanList.map((String jurusan) {
                      return DropdownMenuItem<String>(
                        value: jurusan,
                        child: Text(jurusan),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        _selectedJurusan = newValue;
                      });
                    },
                    validator: (value) => _validateJurusan(),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Semester: ${_semester.toInt()}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Slider(
                    value: _semester,
                    min: 1,
                    max: 8,
                    divisions: 7,
                    label: _semester.toInt().toString(),
                    onChanged: (double value) {
                      setState(() {
                        _semester = value;
                      });
                    },
                  ),
                ],
              ),
            ),
            // Step 3: Hobi dan Persetujuan
            Step(
              title: const Text('Hobi & Persetujuan'),
              isActive: _currentStep >= 2,
              state: _currentStep > 2 ? StepState.complete : StepState.indexed,
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hobi:',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  ..._hobi.keys.map((String key) {
                    return CheckboxListTile(
                      title: Text(key),
                      value: _hobi[key],
                      onChanged: (bool? value) {
                        setState(() {
                          _hobi[key] = value ?? false;
                        });
                      },
                      controlAffinity: ListTileControlAffinity.leading,
                    );
                  }),
                  if (_validateHobi() != null)
                    Padding(
                      padding: const EdgeInsets.only(left: 16, top: 8),
                      child: Text(
                        _validateHobi()!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    title: const Text('Saya menyetujui syarat dan ketentuan'),
                    value: _persetujuan,
                    onChanged: (bool value) {
                      setState(() {
                        _persetujuan = value;
                      });
                    },
                  ),
                  if (_validatePersetujuan() != null && !_persetujuan)
                    Padding(
                      padding: const EdgeInsets.only(left: 16, top: 8),
                      child: Text(
                        _validatePersetujuan()!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                          fontSize: 12,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}