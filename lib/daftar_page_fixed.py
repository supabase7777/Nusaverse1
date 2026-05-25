import re

with open('daftar_page.dart', 'r', encoding='utf-8') as f:
    content = f.read()

old = '''  Future<void> _onBuatAkun() async {
    final name = nameC.text.trim();
    final email = emailC.text.trim().toLowerCase();
    final pass = passC.text.trim();

    if (name.isEmpty || email.isEmpty || pass.isEmpty || _dob == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Semua field wajib diisi")));
      return;
    }

    setState(() => _loading = true);

    try {
      final users = await UserStore.loadUsers();
      if (!mounted) return;
      final exists = users.any((u) => u.email.toLowerCase() == email);

      if (exists) {
        if (!mounted) return;
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Email sudah terdaftar, silakan login")),
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const MasukPage()),
        );
        return;
      }

      users.add(
        User(
          name: name,
          email: email,
          password: pass,
          photoBase64: null,
          birthDate:
              "${_dob!.year.toString().padLeft(4, \'0\')}-"
              "${_dob!.month.toString().padLeft(2, \'0\')}-"
              "${_dob!.day.toString().padLeft(2, \'0\')}",
        ),
      );

      await UserStore.saveUsers(users);
      await AppSession.login(email);
      if (!mounted) return;

      setState(() => _loading = false);

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomePage()),
        (_) => false,
      );
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Gagal buat akun: $e")));
    }
  }'''

new = '''  Future<void> _onBuatAkun() async {
    final name = nameC.text.trim();
    final email = emailC.text.trim().toLowerCase();
    final pass = passC.text.trim();

    if (name.isEmpty || email.isEmpty || pass.isEmpty || _dob == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Semua field wajib diisi")),
      );
      return;
    }

    setState(() => _loading = true);

    final birthDate =
        "${_dob!.year.toString().padLeft(4, \'0\')}-"
        "${_dob!.month.toString().padLeft(2, \'0\')}-"
        "${_dob!.day.toString().padLeft(2, \'0\')}";

    final error = await UserStore.register(
      name: name,
      email: email,
      password: pass,
      birthDate: birthDate,
    );

    if (!mounted) return;
    setState(() => _loading = false);

    if (error == \'email_exists\') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Email sudah terdaftar, silakan login")),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MasukPage()),
      );
      return;
    }

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
      return;
    }

    // Load favorites & history setelah register
    await FavoriteService.load();
    await HistoryService.load();

    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const HomePage()),
      (_) => false,
    );
  }'''

content = content.replace(old, new)
with open('daftar_page.dart', 'w', encoding='utf-8') as f:
    f.write(content)
print("Done" if old not in content else "FAILED - not replaced")
