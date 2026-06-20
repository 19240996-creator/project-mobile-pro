import 'package:flutter/material.dart';
import '../../data_model/pengguna.dart';
import '../../data_model/lowongan.dart';
import '../../data_model/pelamar.dart';
import '../../data_model/peluang_magang.dart';
import '../../repositori/repositori_data.dart';
import '../../repositori/repositori_autentikasi.dart';


class InternshipHomePage extends StatefulWidget {
  const InternshipHomePage({super.key, this.currentUser, this.onLogout});

  final SessionUser? currentUser;
  final VoidCallback? onLogout;

  bool get isAdmin => currentUser?.role == 'Admin';

  @override
  State<InternshipHomePage> createState() => _InternshipHomePageState();
}

class _InternshipHomePageState extends State<InternshipHomePage> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _nikController = TextEditingController();
  final TextEditingController _alamatController = TextEditingController();
  final TextEditingController _noTeleponController = TextEditingController();

  int _currentTabIndex = 0;

  String _jobTypeFilter = 'Semua'; // 'Semua', 'Magang', 'PKL'
  String _selectedDistrict = 'Semua';
  String _selectedMode = 'Semua'; // 'Semua', 'On-site', 'Hybrid', 'Remote'
  String _selectedCompany = 'Semua';
  String _selectedJurusan = 'Semua';
  String _selectedEducation = 'Semua'; // 'Semua', 'SMK', 'Mahasiswa'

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

  static const List<String> _jurusanOptions = <String>[
    'Semua',
    'Teknologi Informasi',
    'Teknik / Mesin',
    'Administrasi / Manajemen',
    'Kimia / Sains',
    'Marketing / Kreatif',
  ];

  List<String> get _companyOptions {
    final List<String> companies = _opportunities.map((InternshipOpportunity item) => item.company).toSet().toList();
    companies.sort();
    return <String>['Semua', ...companies];
  }

  static const List<InternshipOpportunity> _opportunities = <InternshipOpportunity>[
    InternshipOpportunity(
      title: 'Technical Maintenance Intern',
      company: 'PT Toyota Motor Manufacturing Indonesia',
      location: 'KIIC, Telukjambe Barat',
      district: 'Telukjambe Barat',
      audience: 'SMK & Mahasiswa',
      workMode: WorkMode.onsite,
      compensation: 'Rp 1.500.000 + Transport',
      distanceKm: 4.2,
      rating: 4.9,
      skills: <String>['Pneumatic', 'PLC', 'Mechanical Drafting'],
      highlights: <String>['Fasilitas bus jemputan', 'Makan siang gratis', 'Sertifikat industri langsung'],
      isFeatured: true,
      deadline: 'Tutup 18 Juni 2026',
    ),
    InternshipOpportunity(
      title: 'Quality Control Assistant',
      company: 'PT Honda Prospect Motor',
      location: 'Kawasan Industri Mitrakarawang, Karawang Timur',
      district: 'Karawang Timur',
      audience: 'SMK',
      workMode: WorkMode.onsite,
      compensation: 'Uang saku + Makan siang',
      distanceKm: 8.5,
      rating: 4.8,
      skills: <String>['Pengukuran Caliper', '5S/5R', 'Disiplin Kerja'],
      highlights: <String>['Didampingi instruktur senior', 'Lingkungan pabrik modern', 'Sertifikat resmi HPM'],
      isFeatured: true,
      deadline: 'Tutup 21 Juni 2026',
    ),
    InternshipOpportunity(
      title: 'Administrasi Operasional Gudang',
      company: 'PT Pupuk Kujang',
      location: 'Kawasan Industri Kujang, Cikampek',
      district: 'Cikampek',
      audience: 'SMK',
      workMode: WorkMode.onsite,
      compensation: 'Uang makan + sertifikat',
      distanceKm: 15.3,
      rating: 4.7,
      skills: <String>['Microsoft Excel', 'Data Entry', 'Inventarisasi'],
      highlights: <String>['BUMN experience', 'Lingkungan kerja aman', 'Pelatihan safety induksi'],
      isFeatured: false,
      deadline: 'Tutup 24 Juni 2026',
    ),
    InternshipOpportunity(
      title: 'IT Support & Network Intern',
      company: 'PT Sharp Electronics Indonesia',
      location: 'KIIC, Telukjambe Timur',
      district: 'Telukjambe Timur',
      audience: 'Mahasiswa',
      workMode: WorkMode.hybrid,
      compensation: 'Rp 1.200.000 + Sertifikat',
      distanceKm: 5.6,
      rating: 4.9,
      skills: <String>['Networking', 'Troubleshooting', 'Linux'],
      highlights: <String>['Jam kerja fleksibel', 'Bimbingan project web', 'Akses internet kecepatan tinggi'],
      isFeatured: true,
      deadline: 'Tutup 26 Juni 2026',
    ),
    InternshipOpportunity(
      title: 'Lab Analis Kimia Magang',
      company: 'PT Ajinomoto Indonesia',
      location: 'KIIC, Telukjambe Timur',
      district: 'Telukjambe Timur',
      audience: 'SMK & Mahasiswa',
      workMode: WorkMode.onsite,
      compensation: 'Transport + makan siang',
      distanceKm: 6.0,
      rating: 4.7,
      skills: <String>['Laboratorium', 'Kimia Analitik', 'HACCP'],
      highlights: <String>['Peralatan lab standar global', 'Mentor ahli pangan', 'Sertifikat keahlian lab'],
      isFeatured: false,
      deadline: 'Tutup 28 Juni 2026',
    ),
    InternshipOpportunity(
      title: 'Digital Marketing Strategist Intern',
      company: 'PT Nestlé Indonesia',
      location: 'Suryacipta, Karawang Barat',
      district: 'Karawang Barat',
      audience: 'Mahasiswa',
      workMode: WorkMode.remote,
      compensation: 'Uang saku + portofolio',
      distanceKm: 3.1,
      rating: 4.8,
      skills: <String>['Social Media Planning', 'Copywriting', 'Canva'],
      highlights: <String>['Full remote', 'Terbuka bagi semua jurusan', 'Review project mingguan'],
      isFeatured: false,
      deadline: 'Tutup 30 Juni 2026',
    ),
    InternshipOpportunity(
      title: 'Admin PPIC Magang',
      company: 'PT Sungwon Indojaya',
      location: 'Rengasdengklok',
      district: 'Rengasdengklok',
      audience: 'SMK & Mahasiswa',
      workMode: WorkMode.onsite,
      compensation: 'Uang makan harian',
      distanceKm: 19.5,
      rating: 4.6,
      skills: <String>['Microsoft Office', 'Perencanaan Produksi', 'Koordinasi Tim'],
      highlights: <String>['Industri garmen besar Rengasdengklok', 'Pendamping lapangan bersertifikasi', 'Cocok jurusan Administrasi/Manajemen'],
      isFeatured: false,
      deadline: 'Tutup 5 Juli 2026',
    ),
    InternshipOpportunity(
      title: 'Developer Web Desa & IT Support',
      company: 'BUMDes Rawamerta Sejahtera',
      location: 'Rawamerta',
      district: 'Rawamerta',
      audience: 'SMK & Mahasiswa',
      workMode: WorkMode.hybrid,
      compensation: 'Insentif project + portofolio',
      distanceKm: 14.2,
      rating: 4.5,
      skills: <String>['HTML & CSS', 'WordPress', 'Desain Grafis'],
      highlights: <String>['Kontribusi pembangunan desa digital', 'Pendampingan langsung kepala BUMDes', 'Waktu kerja sangat santai'],
      isFeatured: false,
      deadline: 'Tutup 10 Juli 2026',
    ),
  ];

  @override
  void initState() {
    super.initState();
    if (widget.currentUser != null) {
      final Map<String, String>? details = AuthRepository.getProfileDetails(widget.currentUser!.email);
      if (details != null) {
        _nikController.text = details['nik'] ?? '';
        _alamatController.text = details['alamatLengkap'] ?? '';
        _noTeleponController.text = details['noTelepon'] ?? '';
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _nikController.dispose();
    _alamatController.dispose();
    _noTeleponController.dispose();
    super.dispose();
  }

  List<InternshipOpportunity> get _filteredOpportunities {
    final String query = _searchController.text.trim().toLowerCase();

    final List<InternshipOpportunity> matches = _opportunities.where((InternshipOpportunity item) {
      // 1. Job Type Filter (Chips)
      if (_jobTypeFilter != 'Semua') {
        final bool isPkl = item.title.toLowerCase().contains('pkl') || item.title.toLowerCase().contains('prakerin');
        if (_jobTypeFilter == 'Magang' && isPkl) return false;
        if (_jobTypeFilter == 'PKL' && !isPkl) return false;
      }

      // 2. Posisi Search (text field)
      if (query.isNotEmpty) {
        final bool matchesTitle = item.title.toLowerCase().contains(query);
        final bool matchesCompany = item.company.toLowerCase().contains(query);
        final bool matchesLocation = item.location.toLowerCase().contains(query);
        final bool matchesDistrict = item.district.toLowerCase().contains(query);
        final bool matchesSkills = item.skills.any((String skill) => skill.toLowerCase().contains(query));

        if (!matchesTitle && !matchesCompany && !matchesLocation && !matchesDistrict && !matchesSkills) {
          return false;
        }
      }

      // 3. Lokasi Filter (Dropdown)
      if (_selectedDistrict != 'Semua') {
        if (item.district != _selectedDistrict) return false;
      }

      // 4. Mode Kerja Filter (Dropdown)
      if (_selectedMode != 'Semua') {
        final String modeStr = switch (item.workMode) {
          WorkMode.onsite => 'On-site',
          WorkMode.hybrid => 'Hybrid',
          WorkMode.remote => 'Remote',
          WorkMode.all => 'Semua',
        };
        if (modeStr != _selectedMode) return false;
      }

      // 5. Perusahaan Filter (Dropdown)
      if (_selectedCompany != 'Semua') {
        if (item.company != _selectedCompany) return false;
      }

      // 6. Jurusan Filter (Dropdown)
      if (_selectedJurusan != 'Semua') {
        final String titleLower = item.title.toLowerCase();
        final List<String> skillsLower = item.skills.map((s) => s.toLowerCase()).toList();
        
        bool isIT = titleLower.contains('it') || titleLower.contains('web') || titleLower.contains('developer') || titleLower.contains('network') || titleLower.contains('support') ||
                     skillsLower.contains('networking') || skillsLower.contains('troubleshooting') || skillsLower.contains('linux') || skillsLower.contains('html & css') || skillsLower.contains('wordpress') || skillsLower.contains('desain grafis');
        bool isTeknik = titleLower.contains('maintenance') || titleLower.contains('quality') || titleLower.contains('qc') ||
                        skillsLower.contains('pneumatic') || skillsLower.contains('plc') || skillsLower.contains('mechanical drafting') || skillsLower.contains('pengukuran caliper') || skillsLower.contains('5s/5r');
        bool isAdmin = titleLower.contains('administrasi') || titleLower.contains('admin') || titleLower.contains('ppic') ||
                       skillsLower.contains('microsoft excel') || skillsLower.contains('data entry') || skillsLower.contains('inventarisasi') || skillsLower.contains('microsoft office');
        bool isKimia = titleLower.contains('analis') || titleLower.contains('kimia') || titleLower.contains('lab') ||
                       skillsLower.contains('laboratorium') || skillsLower.contains('kimia analitik') || skillsLower.contains('haccp');
        bool isMarketing = titleLower.contains('marketing') || titleLower.contains('digital') || titleLower.contains('design') ||
                           skillsLower.contains('social media planning') || skillsLower.contains('copywriting') || skillsLower.contains('canva') || skillsLower.contains('desain grafis');

        if (_selectedJurusan == 'Teknologi Informasi' && !isIT) return false;
        if (_selectedJurusan == 'Teknik / Mesin' && !isTeknik) return false;
        if (_selectedJurusan == 'Administrasi / Manajemen' && !isAdmin) return false;
        if (_selectedJurusan == 'Kimia / Sains' && !isKimia) return false;
        if (_selectedJurusan == 'Marketing / Kreatif' && !isMarketing) return false;
      }

      // 7. Jenjang Pendidikan Filter (Dropdown)
      if (_selectedEducation != 'Semua') {
        if (!item.audience.toLowerCase().contains(_selectedEducation.toLowerCase())) return false;
      }

      return true;
    }).toList();

    matches.sort((InternshipOpportunity a, InternshipOpportunity b) {
      final int featuredComparison = (b.isFeatured ? 1 : 0).compareTo(a.isFeatured ? 1 : 0);
      if (featuredComparison != 0) {
        return featuredComparison;
      }

      final int ratingComparison = b.rating.compareTo(a.rating);
      if (ratingComparison != 0) {
        return ratingComparison;
      }

      return a.distanceKm.compareTo(b.distanceKm);
    });

    return matches;
  }

  @override
  Widget build(BuildContext context) {
    final List<InternshipOpportunity> filtered = _filteredOpportunities;
    final List<InternshipOpportunity> featured = filtered.where((InternshipOpportunity item) => item.isFeatured).take(3).toList();

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _currentTabIndex,
          children: <Widget>[
            _buildDashboardTab(filtered, featured),
            _buildRiwayatTab(),
            _buildProfilTab(),
          ],
        ),
      ),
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
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history_rounded),
            label: 'Riwayat',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardTab(List<InternshipOpportunity> filtered, List<InternshipOpportunity> featured) {
    return CustomScrollView(
      slivers: <Widget>[
        SliverToBoxAdapter(
          child: _buildHeader(context, filtered.length),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const SizedBox(height: 24),
                _buildFeaturedSection(featured),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      'Daftar peluang terbaik',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF10243E),
                          ),
                    ),
                    Text(
                      '${filtered.length} hasil',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: const Color(0xFF5A6B85),
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (filtered.isEmpty)
                  _EmptyState(onReset: _resetFilters)
                else
                  ...filtered.map((InternshipOpportunity item) => Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: _OpportunityCard(
                          item: item,
                          currentUser: widget.currentUser,
                          onApplied: () {
                            setState(() {});
                          },
                        ),
                      )),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRiwayatTab() {
    final String email = widget.currentUser?.email ?? '';
    final List<ApplicantRecord> userApplicants = DataRepository.instance.applicantsForUser(email);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: <Color>[Color(0xFF0F766E), Color(0xFF155E75), Color(0xFF1D4ED8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Riwayat Pelamar',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Pantau status lamaran magang dan PKL kamu secara real-time.',
                  style: TextStyle(
                    color: Colors.white,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Daftar Lamaran Anda',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: const Color(0xFF10243E),
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 16),
          if (userApplicants.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFE7ECF3)),
              ),
              child: const Column(
                children: <Widget>[
                  Icon(Icons.hourglass_empty_rounded, size: 40, color: Color(0xFF0F766E)),
                  SizedBox(height: 12),
                  Text(
                    'Belum Ada Lamaran',
                    style: TextStyle(
                      color: Color(0xFF10243E),
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Lamaran yang kamu kirim akan muncul di sini.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFF5A6B85),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            )
          else
            ...userApplicants.map((ApplicantRecord app) {
              Vacancy? vacancy;
              try {
                vacancy = DataRepository.instance.vacancies.firstWhere((v) => v.id == app.vacancyId);
              } catch (_) {}

              final String companyName = vacancy?.company ?? 'Perusahaan';
              final Color statusBg = app.status == 'Menunggu'
                  ? const Color(0xFFFEF9C3)
                  : app.status == 'Disetujui'
                      ? const Color(0xFFE7F8EE)
                      : const Color(0xFFFEECEC);
              final Color statusFg = app.status == 'Menunggu'
                  ? const Color(0xFF92400E)
                  : app.status == 'Disetujui'
                      ? const Color(0xFF15803D)
                      : const Color(0xFFB91C1C);

              return Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFE7ECF3)),
                  boxShadow: const <BoxShadow>[
                    BoxShadow(
                      color: Color(0x08000000),
                      blurRadius: 12,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      app.vacancyTitle,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF10243E),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      companyName,
                      style: const TextStyle(
                        color: Color(0xFF5A6B85),
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            const Icon(Icons.map_rounded, size: 16, color: Color(0xFF0F766E)),
                            const SizedBox(width: 6),
                            Text(
                              app.district,
                              style: const TextStyle(
                                color: Color(0xFF5A6B85),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: statusBg,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            app.status == 'Menunggu' ? 'Menunggu Seleksi' : app.status,
                            style: TextStyle(
                              color: statusFg,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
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
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: <Color>[Color(0xFF0F766E), Color(0xFF155E75), Color(0xFF1D4ED8)],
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
                      widget.currentUser?.name.isNotEmpty ?? false
                          ? widget.currentUser!.name.substring(0, 1).toUpperCase()
                          : 'U',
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
                  widget.currentUser?.name ?? 'Pengguna',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    widget.currentUser?.role ?? 'Peserta',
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
            'Lengkapi Profil Anda',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: const Color(0xFF10243E),
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 8),
          const Text(
            'NIK, alamat, dan nomor telepon diperlukan saat Anda melamar lowongan magang atau PKL.',
            style: TextStyle(
              color: Color(0xFF5A6B85),
              fontSize: 14.5,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFE7ECF3)),
            ),
            child: Column(
              children: <Widget>[
                TextField(
                  controller: _nikController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'NIK (Nomor Induk Kependudukan)',
                    prefixIcon: const Icon(Icons.assignment_ind_rounded, color: Color(0xFF0F766E)),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _noTeleponController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: 'Nomor Telepon',
                    prefixIcon: const Icon(Icons.phone_rounded, color: Color(0xFF0F766E)),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _alamatController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: 'Alamat Lengkap',
                    prefixIcon: const Padding(
                      padding: EdgeInsets.only(bottom: 40),
                      child: Icon(Icons.home_rounded, color: Color(0xFF0F766E)),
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
                      final String nik = _nikController.text.trim();
                      final String alamat = _alamatController.text.trim();
                      final String telp = _noTeleponController.text.trim();

                      if (nik.isEmpty || alamat.isEmpty || telp.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Semua field wajib diisi.'),
                            backgroundColor: Color(0xFFB91C1C),
                          ),
                        );
                        return;
                      }

                      if (nik.length != 16) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('NIK harus terdiri dari 16 digit.'),
                            backgroundColor: Color(0xFFB91C1C),
                          ),
                        );
                        return;
                      }

                      if (telp.length < 10) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Nomor telepon minimal 10 digit.'),
                            backgroundColor: Color(0xFFB91C1C),
                          ),
                        );
                        return;
                      }

                      if (widget.currentUser != null) {
                        AuthRepository.updateProfileDetails(
                          widget.currentUser!.email,
                          nik: nik,
                          alamatLengkap: alamat,
                          noTelepon: telp,
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Profil berhasil diperbarui.'),
                            backgroundColor: Color(0xFF0F766E),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.save_rounded),
                    label: const Text(
                      'Simpan Perubahan',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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
          const SizedBox(height: 24),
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
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, int resultCount) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: <Color>[Color(0xFF0F766E), Color(0xFF155E75), Color(0xFF1D4ED8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: <Widget>[
          Positioned(
            right: -30,
            top: -20,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.12),
              ),
            ),
          ),
          Positioned(
            left: -50,
            bottom: -40,
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
                      ),
                      child: const Text(
                        'Karawang Career Finder',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: _resetFilters,
                      icon: const Icon(Icons.tune_rounded),
                      color: Colors.white,
                      tooltip: 'Reset filter',
                    ),
                    if (widget.onLogout != null)
                      IconButton(
                        onPressed: widget.onLogout,
                        icon: const Icon(Icons.logout_rounded),
                        color: Colors.white,
                        tooltip: 'Keluar',
                      ),
                  ],
                ),
                if (widget.currentUser != null) ...<Widget>[
                  const SizedBox(height: 10),
                  Text(
                    'Halo, ${widget.currentUser!.name} · ${widget.currentUser!.role}',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                Text(
                  'Cari magang dan PKL terbaik untuk SMK & mahasiswa di Karawang.',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    height: 1.1,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Filter cepat berdasarkan jurusan, lokasi, and mode kerja. Fokus ke peluang yang paling cocok, bukan sekadar yang paling ramai.',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w500,
                    height: 1.5,
                    color: Colors.white.withValues(alpha: 0.88),
                  ),
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  style: const TextStyle(color: Color(0xFF10243E)),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    hintText: 'Cari jurusan, perusahaan, skill, atau lokasi',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchController.text.isEmpty
                        ? null
                        : IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                            icon: const Icon(Icons.close_rounded),
                          ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                  ),
                ),
                const SizedBox(height: 18),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      _StatBadge(
                        label: 'Hasil aktif',
                        value: '$resultCount',
                        icon: Icons.workspaces_rounded,
                      ),
                      const SizedBox(width: 12),
                      _StatBadge(
                        label: 'Peluang unggulan',
                        value: '${_opportunities.where((InternshipOpportunity item) => item.isFeatured).length}',
                        icon: Icons.star_rounded,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturedSection(List<InternshipOpportunity> featured) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(
              'Rekomendasi utama',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF10243E),
                  ),
            ),
            Text(
              'Top match',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: const Color(0xFF0F766E),
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 270,
          child: featured.isEmpty
              ? const _FeaturedHint()
              : ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: featured.length,
                  separatorBuilder: (BuildContext context, int index) => const SizedBox(width: 12),
                  itemBuilder: (BuildContext context, int index) {
                    final InternshipOpportunity item = featured[index];
                    return _FeaturedCard(item: item);
                  },
                ),
        ),
      ],
    );
  }



  void _resetFilters() {
    setState(() {
      _searchController.clear();
      _jobTypeFilter = 'Semua';
      _selectedDistrict = 'Semua';
      _selectedMode = 'Semua';
      _selectedCompany = 'Semua';
      _selectedJurusan = 'Semua';
      _selectedEducation = 'Semua';
    });
  }
}


class _StatBadge extends StatelessWidget {
  const _StatBadge({required this.label, required this.value, required this.icon});

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    value,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    label,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.82),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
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

class _FeaturedHint extends StatelessWidget {
  const _FeaturedHint();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5F3),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          const Icon(Icons.auto_awesome_rounded, color: Color(0xFF0F766E)),
          const SizedBox(height: 10),
          Text(
            'Belum ada rekomendasi yang cocok.',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF10243E),
                ),
          ),
          const SizedBox(height: 4),
          Text(
            'Coba ubah filter target, lokasi, atau kata kunci pencarian.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF5A6B85),
                ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onReset});

  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE7ECF3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Icon(Icons.manage_search_rounded, color: Color(0xFF0F766E), size: 30),
          const SizedBox(height: 10),
          Text(
            'Tidak ada hasil yang cocok.',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF10243E),
                ),
          ),
          const SizedBox(height: 6),
          Text(
            'Coba ubah kata kunci, lokasi, atau target siswa/mahasiswa.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF5A6B85),
                ),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: onReset,
            icon: const Icon(Icons.restart_alt_rounded),
            label: const Text('Reset filter'),
          ),
        ],
      ),
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({required this.item});

  final InternshipOpportunity item;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 290,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: <Color>[Color(0xFF10243E), Color(0xFF164E63)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x1A0F172A),
            blurRadius: 18,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Logo
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(4),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: item.logoPath.isNotEmpty
                      ? Image.asset(
                          item.logoPath,
                          fit: BoxFit.contain,
                          errorBuilder: (BuildContext context, Object error, StackTrace? stackTrace) =>
                              const Icon(Icons.business_rounded, color: Color(0xFF0F766E), size: 20),
                        )
                      : const Icon(Icons.business_rounded, color: Color(0xFF0F766E), size: 20),
                ),
              ),
              // Rating Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(Icons.star_rounded, color: Color(0xFFFBBF24), size: 16),
                    const SizedBox(width: 4),
                    Text(
                      item.rating.toStringAsFixed(1),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  item.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Text(
                  item.company,
                  style: TextStyle(
                    fontSize: 13.5,
                    color: Colors.white.withValues(alpha: 0.9),
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          _MetaText(
            icon: Icons.location_on_rounded,
            text: item.location,
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Expanded(
                child: Text(
                  item.compensation,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.86),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                item.deadline,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6),
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetaText extends StatelessWidget {
  const _MetaText({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Icon(icon, color: Colors.white.withValues(alpha: 0.82), size: 17),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _OpportunityCard extends StatelessWidget {
  const _OpportunityCard({
    required this.item,
    this.currentUser,
    this.onApplied,
  });

  final InternshipOpportunity item;
  final SessionUser? currentUser;
  final VoidCallback? onApplied;

  bool get isAdmin => currentUser?.role == 'Admin';

  Vacancy? get matchedVacancy {
    try {
      return DataRepository.instance.vacancies.firstWhere(
        (Vacancy v) => v.title.toLowerCase().trim() == item.title.toLowerCase().trim() &&
            v.company.toLowerCase().trim() == item.company.toLowerCase().trim()
      );
    } catch (_) {
      return null;
    }
  }

  String? getApplicationStatus(int vacancyId) {
    if (currentUser == null) return null;
    try {
      final ApplicantRecord app = DataRepository.instance.applicants.firstWhere(
        (ApplicantRecord a) => a.email == currentUser!.email && a.vacancyId == vacancyId
      );
      return app.status;
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final Vacancy? vacancy = matchedVacancy;
    final int remaining = vacancy != null ? DataRepository.instance.remainingSlots(vacancy.id) : 0;
    final int total = vacancy?.totalSlots ?? 0;
    final String? appStatus = vacancy != null ? getApplicationStatus(vacancy.id) : null;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE7ECF3)),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x0C0F172A),
            blurRadius: 18,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Logo
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                  boxShadow: const <BoxShadow>[
                    BoxShadow(
                      color: Color(0x08000000),
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(6),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: item.logoPath.isNotEmpty
                      ? Image.asset(
                          item.logoPath,
                          fit: BoxFit.contain,
                          errorBuilder: (BuildContext context, Object error, StackTrace? stackTrace) =>
                              const Icon(Icons.business_rounded, color: Color(0xFF0F766E), size: 28),
                        )
                      : const Icon(Icons.business_rounded, color: Color(0xFF0F766E), size: 28),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            item.title,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF10243E),
                            ),
                          ),
                        ),
                        if (item.isFeatured)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8F5F3),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Text(
                              'Featured',
                              style: TextStyle(
                                color: Color(0xFF0F766E),
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      item.company,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14.5,
                        color: Color(0xFF5A6B85),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      const Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 18),
                      const SizedBox(width: 4),
                      Text(
                        item.rating.toStringAsFixed(1),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF10243E),
                        ),
                      ),
                    ],
                  ),
                  if (isAdmin)
                    Text(
                      '${item.distanceKm.toStringAsFixed(1)} km',
                      style: const TextStyle(
                        color: Color(0xFF5A6B85),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              _InfoPill(
                icon: Icons.school_rounded,
                label: item.audience,
              ),
              _InfoPill(
                icon: _workModeIcon(item.workMode),
                label: _workModeLabel(item.workMode),
              ),
              _InfoPill(
                icon: Icons.location_on_rounded,
                label: item.location,
              ),
              _InfoPill(
                icon: Icons.event_available_rounded,
                label: item.deadline,
              ),
              if (vacancy != null)
                _InfoPill(
                  icon: Icons.people_alt_rounded,
                  label: remaining > 0 ? 'Sisa: $remaining / $total slot' : 'Kuota Penuh',
                  iconColor: remaining > 0 ? const Color(0xFF0F766E) : const Color(0xFFB91C1C),
                  backgroundColor: remaining > 0 ? const Color(0xFFE6F7F5) : const Color(0xFFFEECEC),
                  textColor: remaining > 0 ? const Color(0xFF0F766E) : const Color(0xFFB91C1C),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Skill yang dicari',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: const Color(0xFF5A6B85),
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: item.skills
                .map(
                  (String skill) => Chip(
                    label: Text(skill),
                    backgroundColor: const Color(0xFFF2F7FB),
                    side: BorderSide.none,
                    labelStyle: const TextStyle(
                      color: Color(0xFF10243E),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 14),
          Text(
            'Sorotan program',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: const Color(0xFF5A6B85),
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          ...item.highlights.map(
            (String highlight) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: Color(0xFF0F766E),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      highlight,
                      style: const TextStyle(
                        color: Color(0xFF334155),
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: () {
              if (isAdmin) {
                return Tooltip(
                  message: 'Admin mengelola pelamar melalui dashboard admin',
                  child: FilledButton.icon(
                    onPressed: null,
                    icon: const Icon(Icons.admin_panel_settings_rounded),
                    label: const Text('Kelola di Dashboard Admin'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                );
              }

              final String label = item.title.toLowerCase().contains('pkl') ? 'Daftar PKL' : 'Daftar Magang';

              if (appStatus != null) {
                final String statusLabel = appStatus == 'Menunggu'
                    ? 'Menunggu Seleksi'
                    : appStatus == 'Disetujui'
                        ? 'Diterima ✓'
                        : 'Ditolak ✗';
                final Color btnBg = appStatus == 'Menunggu'
                    ? const Color(0xFFFEF9C3)
                    : appStatus == 'Disetujui'
                        ? const Color(0xFFE7F8EE)
                        : const Color(0xFFFEECEC);
                final Color btnFg = appStatus == 'Menunggu'
                    ? const Color(0xFF92400E)
                    : appStatus == 'Disetujui'
                        ? const Color(0xFF15803D)
                        : const Color(0xFFB91C1C);
                final IconData icon = appStatus == 'Menunggu'
                    ? Icons.hourglass_empty_rounded
                    : appStatus == 'Disetujui'
                        ? Icons.check_circle_rounded
                        : Icons.cancel_rounded;

                return FilledButton.icon(
                  onPressed: null,
                  icon: Icon(icon, color: btnFg),
                  label: Text('$label ($statusLabel)'),
                  style: FilledButton.styleFrom(
                    backgroundColor: btnBg,
                    disabledBackgroundColor: btnBg,
                    disabledForegroundColor: btnFg,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                );
              }

              if (vacancy == null || remaining <= 0) {
                return FilledButton.icon(
                  onPressed: null,
                  icon: const Icon(Icons.block_rounded),
                  label: const Text('Kuota Penuh'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                );
              }

              return FilledButton.icon(
                onPressed: () {
                  String nik = '';
                  String alamat = '';
                  String telp = '';
                  if (currentUser != null) {
                    final Map<String, String>? details = AuthRepository.getProfileDetails(currentUser!.email);
                    if (details != null) {
                      nik = details['nik'] ?? '';
                      alamat = details['alamatLengkap'] ?? '';
                      telp = details['noTelepon'] ?? '';
                    }
                  }

                  if (nik.trim().isEmpty || alamat.trim().isEmpty || telp.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Lengkapi NIK, alamat lengkap, dan no telepon di menu Profil sebelum melamar.'),
                        backgroundColor: Color(0xFFB91C1C),
                      ),
                    );
                    return;
                  }

                  final String? error = DataRepository.instance.apply(
                    name: currentUser?.name ?? 'Anonim',
                    email: currentUser?.email ?? 'anon@mail.com',
                    vacancyId: vacancy.id,
                    nik: nik,
                    alamatLengkap: alamat,
                    noTelepon: telp,
                  );
                  if (error != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(error),
                        backgroundColor: const Color(0xFFB91C1C),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Pendaftaran untuk "$label" berhasil dikirim! Menunggu seleksi admin.'),
                        backgroundColor: const Color(0xFF0F766E),
                      ),
                    );
                    onApplied?.call();
                  }
                },
                icon: const Icon(Icons.how_to_reg_rounded),
                label: Text(label),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF0F766E),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              );
            }(),
          ),
        ],
      ),
    );
  }

  IconData _workModeIcon(WorkMode workMode) {
    return switch (workMode) {
      WorkMode.onsite => Icons.apartment_rounded,
      WorkMode.hybrid => Icons.cases_rounded,
      WorkMode.remote => Icons.laptop_mac_rounded,
      WorkMode.all => Icons.all_inclusive_rounded,
    };
  }

  String _workModeLabel(WorkMode workMode) {
    return switch (workMode) {
      WorkMode.onsite => 'On-site',
      WorkMode.hybrid => 'Hybrid',
      WorkMode.remote => 'Remote',
      WorkMode.all => 'Semua mode',
    };
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({
    required this.icon,
    required this.label,
    this.iconColor,
    this.backgroundColor,
    this.textColor,
  });

  final IconData icon;
  final String label;
  final Color? iconColor;
  final Color? backgroundColor;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    final double maxPillWidth = MediaQuery.of(context).size.width - 80;
    return Container(
      constraints: BoxConstraints(maxWidth: maxPillWidth),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: backgroundColor ?? const Color(0xFFF2F7FB),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 16, color: iconColor ?? const Color(0xFF0F766E)),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
              style: TextStyle(
                color: textColor ?? const Color(0xFF10243E),
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
