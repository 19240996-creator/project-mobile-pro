import 'package:flutter/material.dart';
import '../../data_model/pengguna.dart';
import '../../data_model/lowongan.dart';
import '../../data_model/pelamar.dart';
import '../../repositori/repositori_data.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({
    super.key,
    required this.currentUser,
    required this.onLogout,
  });

  final SessionUser currentUser;
  final VoidCallback onLogout;

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  int _currentTabIndex = 0;
  String _selectedDistrict = 'Semua';
  final DataRepository _repo = DataRepository.instance;

  final TextEditingController _addTitleController = TextEditingController();
  final TextEditingController _addCompanyController = TextEditingController();
  String _addDistrict = 'Karawang Barat';
  String _addStatus = 'Aktif';
  final TextEditingController _addSlotsController = TextEditingController(
    text: '3',
  );

  @override
  void dispose() {
    _addTitleController.dispose();
    _addCompanyController.dispose();
    _addSlotsController.dispose();
    super.dispose();
  }

  static const List<String> _districtOptions = <String>[
    'Semua',
    'Karawang Barat',
    'Karawang Timur',
    'Telukjambe Timur',
    'Telukjambe Barat',
    'Cikampek',
    'Rengasdengklok',
    'Rawamerta',
  ];

  List<Vacancy> get _filteredVacancies {
    if (_selectedDistrict == 'Semua') {
      return _repo.vacancies;
    }
    return _repo.vacancies
        .where((Vacancy item) => item.district == _selectedDistrict)
        .toList();
  }

  List<ApplicantRecord> get _filteredApplicants {
    if (_selectedDistrict == 'Semua') {
      return _repo.applicants;
    }
    return _repo.applicants
        .where((ApplicantRecord item) => item.district == _selectedDistrict)
        .toList();
  }

  int get _waitingApplicantsCount {
    return _repo.applicants
        .where((ApplicantRecord item) => item.status == 'Menunggu')
        .length;
  }

  Future<void> _showVacancyDialog({Vacancy? existing}) async {
    final TextEditingController titleController = TextEditingController(
      text: existing?.title ?? '',
    );
    final TextEditingController companyController = TextEditingController(
      text: existing?.company ?? '',
    );
    String district = existing?.district ?? 'Karawang Barat';
    String status = existing?.status ?? 'Aktif';
    final TextEditingController slotsController = TextEditingController(
      text: '${existing?.totalSlots ?? 3}',
    );

    await showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setDialogState) {
            return AlertDialog(
              title: Text(
                existing == null ? 'Tambah Lowongan' : 'Edit Lowongan',
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'Posisi lowongan',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: companyController,
                      decoration: const InputDecoration(
                        labelText: 'Nama perusahaan',
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: district,
                      decoration: const InputDecoration(labelText: 'Kecamatan'),
                      items: _districtOptions
                          .where((String item) => item != 'Semua')
                          .map(
                            (String item) => DropdownMenuItem<String>(
                              value: item,
                              child: Text(item),
                            ),
                          )
                          .toList(),
                      onChanged: (String? value) {
                        if (value != null) {
                          setDialogState(() {
                            district = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: status,
                      decoration: const InputDecoration(labelText: 'Status'),
                      items: const <DropdownMenuItem<String>>[
                        DropdownMenuItem<String>(
                          value: 'Aktif',
                          child: Text('Aktif'),
                        ),
                        DropdownMenuItem<String>(
                          value: 'Draft',
                          child: Text('Draft'),
                        ),
                        DropdownMenuItem<String>(
                          value: 'Ditutup',
                          child: Text('Ditutup'),
                        ),
                      ],
                      onChanged: (String? value) {
                        if (value != null) {
                          setDialogState(() {
                            status = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: slotsController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Jumlah kuota',
                      ),
                    ),
                  ],
                ),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Batal'),
                ),
                FilledButton(
                  onPressed: () {
                    final String title = titleController.text.trim();
                    final String company = companyController.text.trim();
                    if (title.isEmpty || company.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Posisi dan nama perusahaan wajib diisi.',
                          ),
                        ),
                      );
                      return;
                    }

                    final int slots = int.tryParse(slotsController.text) ?? 3;
                    final bool isNew = existing == null;
                    setState(() {
                      if (isNew) {
                        _repo.addVacancy(
                          title: title,
                          company: company,
                          district: district,
                          status: status,
                          totalSlots: slots,
                        );
                      } else {
                        _repo.updateVacancy(
                          existing.id,
                          title: title,
                          company: company,
                          district: district,
                          status: status,
                          totalSlots: slots,
                        );
                      }
                    });

                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      SnackBar(
                        content: Text(
                          isNew
                              ? 'Lowongan "$title" berhasil ditambahkan.'
                              : 'Lowongan "$title" berhasil diperbarui.',
                        ),
                        backgroundColor: const Color(0xFF0F766E),
                      ),
                    );
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );

    titleController.dispose();
    companyController.dispose();
  }

  Future<void> _deleteVacancy(Vacancy item) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Hapus lowongan'),
          content: Text('Yakin hapus ${item.title} dari ${item.company}?'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      setState(() {
        _repo.removeVacancy(item.id);
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lowongan "${item.title}" berhasil dihapus.'),
            backgroundColor: const Color(0xFFB91C1C),
          ),
        );
      }
    }
  }

  Future<void> _confirmAndUpdateApplicantStatus(
    int id,
    String name,
    String status,
  ) async {
    final String actionLabel = status == 'Disetujui' ? 'menyetujui' : 'menolak';
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('${status == 'Disetujui' ? 'Setujui' : 'Tolak'} Pelamar'),
          content: Text('Yakin ingin $actionLabel pendaftar "$name"?'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Batal'),
            ),
            FilledButton(
              style: status == 'Ditolak'
                  ? FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFB91C1C),
                    )
                  : null,
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(status == 'Disetujui' ? 'Setujui' : 'Tolak'),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      setState(() {
        _repo.updateApplicantStatus(id, status);
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Pendaftar "$name" telah di${status.toLowerCase()}.'),
            backgroundColor: status == 'Disetujui'
                ? const Color(0xFF15803D)
                : const Color(0xFFB91C1C),
          ),
        );
      }
    }
  }

  Widget _buildDashboardTab(
    List<Vacancy> vacancies,
    List<ApplicantRecord> applicants,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Header Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: <Color>[Color(0xFF0F766E), Color(0xFF1D4ED8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const Expanded(
                      child: Text(
                        'Dashboard Admin',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: widget.onLogout,
                      icon: const Icon(Icons.logout_rounded),
                      color: Colors.white,
                      tooltip: 'Keluar',
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Halo, ${widget.currentUser.name}. Kelola data magang/PKL Karawang dari sini.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // Stats Row
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Expanded(
                  child: _AdminStatCard(
                    label: 'Peluang Aktif',
                    value:
                        '${_repo.vacancies.where((Vacancy item) => item.status == 'Aktif').length}',
                    icon: Icons.work_history_rounded,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _AdminStatCard(
                    label: 'Total Pelamar',
                    value: '${_repo.applicants.length}',
                    icon: Icons.person_add_alt_1_rounded,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Expanded(
                  child: _AdminStatCard(
                    label: 'Menunggu Review',
                    value: '$_waitingApplicantsCount',
                    icon: Icons.pending_actions_rounded,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _AdminStatCard(
                    label: 'Area Filter Aktif',
                    value: _selectedDistrict == 'Semua' ? 'Semua' : '1',
                    icon: Icons.map_rounded,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Filter Kecamatan',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: const Color(0xFF10243E),
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _districtOptions
                .map(
                  (String district) => FilterChip(
                    label: Text(district),
                    selected: _selectedDistrict == district,
                    onSelected: (_) {
                      setState(() {
                        _selectedDistrict = district;
                      });
                    },
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 20),
          Text(
            'Aksi Cepat Admin',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: const Color(0xFF10243E),
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: <Widget>[
              _AdminActionChip(
                icon: Icons.add_business_rounded,
                label: 'Tambah Lowongan',
                onTap: () {
                  setState(() {
                    _currentTabIndex = 1;
                  });
                },
              ),
              _AdminActionChip(
                icon: Icons.fact_check_rounded,
                label: 'Verifikasi Pelamar',
                onTap: () {
                  setState(() {
                    _currentTabIndex = 2;
                  });
                },
              ),
              _AdminActionChip(
                icon: Icons.map_rounded,
                label: 'Atur Wilayah Karawang',
                onTap: () {
                  setState(() {
                    _selectedDistrict = 'Semua';
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Kelola Lowongan (CRUD)',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: const Color(0xFF10243E),
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          if (vacancies.isEmpty)
            const _AdminEmptyCard(
              message: 'Belum ada lowongan di filter kecamatan ini.',
            )
          else
            ...vacancies.map(
              (Vacancy item) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _AdminVacancyCard(
                  item: item,
                  onEdit: () => _showVacancyDialog(existing: item),
                  onDelete: () => _deleteVacancy(item),
                ),
              ),
            ),
          const SizedBox(height: 20),
          Text(
            'Approval Pelamar',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: const Color(0xFF10243E),
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          if (applicants.isEmpty)
            const _AdminEmptyCard(
              message: 'Tidak ada pelamar untuk kecamatan ini.',
            )
          else
            ...applicants.map(
              (ApplicantRecord item) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _AdminApplicantCard(
                  item: item,
                  onApprove: () => _confirmAndUpdateApplicantStatus(
                    item.id,
                    item.name,
                    'Disetujui',
                  ),
                  onReject: () => _confirmAndUpdateApplicantStatus(
                    item.id,
                    item.name,
                    'Ditolak',
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTambahLowonganTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Header Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: <Color>[Color(0xFF0F766E), Color(0xFF1D4ED8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Tambah Lowongan',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Buat peluang magang/PKL baru untuk industri di Karawang.',
                  style: TextStyle(color: Colors.white, height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFE7ECF3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Formulir Lowongan Baru',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: const Color(0xFF10243E),
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _addTitleController,
                  decoration: InputDecoration(
                    labelText: 'Posisi Lowongan',
                    prefixIcon: const Icon(
                      Icons.badge_rounded,
                      color: Color(0xFF0F766E),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _addCompanyController,
                  decoration: InputDecoration(
                    labelText: 'Nama Perusahaan',
                    prefixIcon: const Icon(
                      Icons.business_rounded,
                      color: Color(0xFF0F766E),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _addDistrict,
                  decoration: InputDecoration(
                    labelText: 'Kecamatan',
                    prefixIcon: const Icon(
                      Icons.map_rounded,
                      color: Color(0xFF0F766E),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  items: _districtOptions
                      .where((String item) => item != 'Semua')
                      .map(
                        (String item) => DropdownMenuItem<String>(
                          value: item,
                          child: Text(item),
                        ),
                      )
                      .toList(),
                  onChanged: (String? value) {
                    if (value != null) {
                      setState(() {
                        _addDistrict = value;
                      });
                    }
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _addStatus,
                  decoration: InputDecoration(
                    labelText: 'Status',
                    prefixIcon: const Icon(
                      Icons.info_rounded,
                      color: Color(0xFF0F766E),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  items: const <DropdownMenuItem<String>>[
                    DropdownMenuItem<String>(
                      value: 'Aktif',
                      child: Text('Aktif'),
                    ),
                    DropdownMenuItem<String>(
                      value: 'Draft',
                      child: Text('Draft'),
                    ),
                    DropdownMenuItem<String>(
                      value: 'Ditutup',
                      child: Text('Ditutup'),
                    ),
                  ],
                  onChanged: (String? value) {
                    if (value != null) {
                      setState(() {
                        _addStatus = value;
                      });
                    }
                  },
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _addSlotsController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Jumlah Kuota',
                    prefixIcon: const Icon(
                      Icons.people_rounded,
                      color: Color(0xFF0F766E),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton.icon(
                    onPressed: () {
                      final String title = _addTitleController.text.trim();
                      final String company = _addCompanyController.text.trim();
                      if (title.isEmpty || company.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Posisi dan nama perusahaan wajib diisi.',
                            ),
                          ),
                        );
                        return;
                      }
                      final int slots =
                          int.tryParse(_addSlotsController.text) ?? 3;
                      setState(() {
                        _repo.addVacancy(
                          title: title,
                          company: company,
                          district: _addDistrict,
                          status: _addStatus,
                          totalSlots: slots,
                        );
                        _addTitleController.clear();
                        _addCompanyController.clear();
                        _addSlotsController.text = '3';
                        _currentTabIndex = 0; // return to dashboard
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Lowongan "$title" berhasil ditambahkan.',
                          ),
                          backgroundColor: const Color(0xFF0F766E),
                        ),
                      );
                    },
                    icon: const Icon(Icons.save_rounded),
                    label: const Text(
                      'Simpan Lowongan',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF0F766E),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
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

  Widget _buildVerifikasiTab(List<ApplicantRecord> applicants) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Header Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: <Color>[Color(0xFF0F766E), Color(0xFF1D4ED8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text(
                  'Verifikasi Pelamar',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Review dan verifikasi status pendaftaran calon peserta magang/PKL.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // Stats Row
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Expanded(
                  child: _AdminStatCard(
                    label: 'Menunggu Review',
                    value: '$_waitingApplicantsCount',
                    icon: Icons.pending_actions_rounded,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _AdminStatCard(
                    label: 'Total Pelamar',
                    value: '${_repo.applicants.length}',
                    icon: Icons.person_add_alt_1_rounded,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Filter Kecamatan',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: const Color(0xFF10243E),
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _districtOptions
                .map(
                  (String district) => FilterChip(
                    label: Text(district),
                    selected: _selectedDistrict == district,
                    onSelected: (_) {
                      setState(() {
                        _selectedDistrict = district;
                      });
                    },
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                'Approval Pelamar',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: const Color(0xFF10243E),
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                '${applicants.length} Pelamar',
                style: const TextStyle(
                  color: Color(0xFF5A6B85),
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (applicants.isEmpty)
            const _AdminEmptyCard(
              message: 'Tidak ada pelamar untuk kecamatan ini.',
            )
          else
            ...applicants.map(
              (ApplicantRecord item) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _AdminApplicantCard(
                  item: item,
                  onApprove: () => _confirmAndUpdateApplicantStatus(
                    item.id,
                    item.name,
                    'Disetujui',
                  ),
                  onReject: () => _confirmAndUpdateApplicantStatus(
                    item.id,
                    item.name,
                    'Ditolak',
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildProfilTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Header Card with Avatar
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: <Color>[Color(0xFF0F766E), Color(0xFF1D4ED8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: <Widget>[
                CircleAvatar(
                  radius: 45,
                  backgroundColor: Colors.white.withValues(alpha: 0.2),
                  child: CircleAvatar(
                    radius: 41,
                    backgroundColor: Colors.white,
                    child: Text(
                      widget.currentUser.name.isNotEmpty
                          ? widget.currentUser.name
                                .substring(0, 1)
                                .toUpperCase()
                          : 'A',
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F766E),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  widget.currentUser.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    widget.currentUser.role,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Informasi Akun',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: const Color(0xFF10243E),
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFE7ECF3)),
            ),
            child: Column(
              children: <Widget>[
                _buildInfoRow(
                  icon: Icons.person_rounded,
                  label: 'Nama Lengkap',
                  value: widget.currentUser.name,
                ),
                const Divider(height: 24, color: Color(0xFFE7ECF3)),
                _buildInfoRow(
                  icon: Icons.email_rounded,
                  label: 'Alamat Email',
                  value: widget.currentUser.email,
                ),
                const Divider(height: 24, color: Color(0xFFE7ECF3)),
                _buildInfoRow(
                  icon: Icons.security_rounded,
                  label: 'Hak Akses',
                  value: widget.currentUser.role,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Statistik Sistem',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: const Color(0xFF10243E),
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFE7ECF3)),
                    ),
                    child: Column(
                      children: <Widget>[
                        const Text(
                          'Total Lowongan',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF5A6B85),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${_repo.vacancies.length}',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF10243E),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFE7ECF3)),
                    ),
                    child: Column(
                      children: <Widget>[
                        const Text(
                          'Total Pelamar',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF5A6B85),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${_repo.applicants.length}',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF10243E),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: OutlinedButton.icon(
              onPressed: widget.onLogout,
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFB91C1C),
                side: const BorderSide(color: Color(0xFFFCA5A5)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                backgroundColor: const Color(0xFFFEF2F2),
              ),
              icon: const Icon(Icons.logout_rounded),
              label: const Text(
                'Keluar dari Akun',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: <Widget>[
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFFF2F7FB),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: const Color(0xFF0F766E), size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF5A6B85),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF10243E),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Vacancy> vacancies = _filteredVacancies;
    final List<ApplicantRecord> applicants = _filteredApplicants;

    Widget body;
    if (_currentTabIndex == 0) {
      body = _buildDashboardTab(vacancies, applicants);
    } else if (_currentTabIndex == 1) {
      body = _buildTambahLowonganTab();
    } else if (_currentTabIndex == 2) {
      body = _buildVerifikasiTab(applicants);
    } else {
      body = _buildProfilTab();
    }

    return Scaffold(
      body: SafeArea(child: body),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentTabIndex,
        onDestinationSelected: (int index) {
          setState(() {
            _currentTabIndex = index;
          });
        },
        destinations: const <Widget>[
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(
              Icons.dashboard_rounded,
              color: Color(0xFF0F766E),
            ),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline_rounded),
            selectedIcon: Icon(
              Icons.add_circle_rounded,
              color: Color(0xFF0F766E),
            ),
            label: 'Tambah',
          ),
          NavigationDestination(
            icon: Icon(Icons.how_to_reg_outlined),
            selectedIcon: Icon(
              Icons.how_to_reg_rounded,
              color: Color(0xFF0F766E),
            ),
            label: 'Verifikasi',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded, color: Color(0xFF0F766E)),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

class _AdminStatCard extends StatelessWidget {
  const _AdminStatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE7ECF3)),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFE6F7F5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFF0F766E)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  value,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                    color: Color(0xFF10243E),
                  ),
                ),
                Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF5A6B85),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminVacancyCard extends StatelessWidget {
  const _AdminVacancyCard({
    required this.item,
    required this.onEdit,
    required this.onDelete,
  });

  final Vacancy item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE7ECF3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Logo
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                padding: const EdgeInsets.all(4),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: item.logoPath.isNotEmpty
                      ? Image.asset(
                          item.logoPath,
                          fit: BoxFit.contain,
                          errorBuilder:
                              (
                                BuildContext context,
                                Object error,
                                StackTrace? stackTrace,
                              ) => const Icon(
                                Icons.business_rounded,
                                color: Color(0xFF0F766E),
                                size: 24,
                              ),
                        )
                      : const Icon(
                          Icons.business_rounded,
                          color: Color(0xFF0F766E),
                          size: 24,
                        ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      item.title,
                      style: const TextStyle(
                        color: Color(0xFF10243E),
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${item.company} · ${item.district}',
                      style: const TextStyle(
                        color: Color(0xFF5A6B85),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: item.status == 'Aktif'
                      ? const Color(0xFFE7F8EE)
                      : item.status == 'Draft'
                      ? const Color(0xFFFEF9C3)
                      : const Color(0xFFFEECEC),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  item.status,
                  style: TextStyle(
                    color: item.status == 'Aktif'
                        ? const Color(0xFF15803D)
                        : item.status == 'Draft'
                        ? const Color(0xFF92400E)
                        : const Color(0xFFB91C1C),
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: onEdit,
                icon: const Icon(Icons.edit_rounded),
                label: const Text('Edit'),
              ),
              TextButton.icon(
                onPressed: onDelete,
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFFB91C1C),
                ),
                icon: const Icon(Icons.delete_rounded),
                label: const Text('Hapus'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AdminApplicantCard extends StatelessWidget {
  const _AdminApplicantCard({
    required this.item,
    required this.onApprove,
    required this.onReject,
  });

  final ApplicantRecord item;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  Vacancy? get matchedVacancy {
    try {
      return DataRepository.instance.vacancies.firstWhere(
        (Vacancy v) => v.id == item.vacancyId,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final Vacancy? vacancy = matchedVacancy;
    final String logoPath = vacancy?.logoPath ?? '';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE7ECF3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Logo
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                padding: const EdgeInsets.all(4),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: logoPath.isNotEmpty
                      ? Image.asset(
                          logoPath,
                          fit: BoxFit.contain,
                          errorBuilder:
                              (
                                BuildContext context,
                                Object error,
                                StackTrace? stackTrace,
                              ) => const Icon(
                                Icons.business_rounded,
                                color: Color(0xFF0F766E),
                                size: 24,
                              ),
                        )
                      : const Icon(
                          Icons.business_rounded,
                          color: Color(0xFF0F766E),
                          size: 24,
                        ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      item.name,
                      style: const TextStyle(
                        color: Color(0xFF10243E),
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${item.vacancyTitle} · ${item.district}',
                      style: const TextStyle(
                        color: Color(0xFF5A6B85),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (item.nik.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 6),
                      Text(
                        'NIK: ${item.nik}',
                        style: const TextStyle(
                          color: Color(0xFF1D4ED8),
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ],
                    if (item.noTelepon.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 4),
                      Text(
                        'No. Telp: ${item.noTelepon}',
                        style: const TextStyle(
                          color: Color(0xFF10243E),
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                    if (item.alamatLengkap.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 4),
                      Text(
                        'Alamat: ${item.alamatLengkap}',
                        style: const TextStyle(
                          color: Color(0xFF5A6B85),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: item.status == 'Disetujui'
                      ? const Color(0xFFE7F8EE)
                      : item.status == 'Ditolak'
                      ? const Color(0xFFFEECEC)
                      : const Color(0xFFE8F5F3),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  item.status,
                  style: TextStyle(
                    color: item.status == 'Disetujui'
                        ? const Color(0xFF15803D)
                        : item.status == 'Ditolak'
                        ? const Color(0xFFB91C1C)
                        : const Color(0xFF0F766E),
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
              const Spacer(),
              TextButton(onPressed: onReject, child: const Text('Tolak')),
              FilledButton.tonal(
                onPressed: onApprove,
                child: const Text('Setujui'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AdminEmptyCard extends StatelessWidget {
  const _AdminEmptyCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE7ECF3)),
      ),
      child: Text(
        message,
        style: const TextStyle(
          color: Color(0xFF5A6B85),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _AdminActionChip extends StatelessWidget {
  const _AdminActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF2F7FB),
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(icon, size: 18, color: const Color(0xFF0F766E)),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Color(0xFF10243E),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
