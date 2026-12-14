import 'package:material_ui/material_ui.dart';

import '../providers/liste_provider.dart';

void informer(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

Future<void> ouvrirFormulaire(BuildContext context, Widget form) async {
  final saved = await Navigator.push<bool>(
    context,
    MaterialPageRoute(builder: (_) => form),
  );
  if (context.mounted && saved == true) {
    informer(context, 'Enregistrement effectué.');
  }
}

Future<void> supprimer(
  BuildContext context,
  String nom,
  Future<void> Function() action,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Confirmer la suppression'),
      content: Text('Supprimer « $nom » ? Cette action est définitive.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Supprimer'),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;
  try {
    await action();
    if (context.mounted) informer(context, 'Suppression effectuée.');
  } catch (e) {
    if (context.mounted) informer(context, e.toString());
  }
}

String? nomRequis(String? s) => (s ?? '').trim().isEmpty ? 'Nom requis' : null;

class Fiche extends StatefulWidget {
  const Fiche({
    super.key,
    required this.titre,
    required this.champs,
    required this.save,
  });
  final String titre;
  final List<Widget> champs;
  final Future<void> Function() save;

  @override
  State<Fiche> createState() => _FicheState();
}

class _FicheState extends State<Fiche> {
  final keyForm = GlobalKey<FormState>();
  bool saving = false;
  Future<void> submit() async {
    if (saving || !keyForm.currentState!.validate()) return;
    keyForm.currentState!.save();
    FocusScope.of(context).unfocus();
    setState(() => saving = true);
    try {
      await widget.save();
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => saving = false);
      informer(context, e.toString());
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !saving,
    child: Scaffold(
      appBar: AppBar(title: Text(widget.titre)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Form(
              key: keyForm,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final field in widget.champs) ...[
                      field,
                      const SizedBox(height: 18),
                    ],
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                      ),
                      onPressed: saving ? null : submit,
                      icon: saving
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.check_rounded),
                      label: Text(saving ? 'Enregistrement…' : 'Enregistrer'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class Liste<T> extends StatelessWidget {
  const Liste({
    super.key,
    required this.titre,
    required this.vide,
    required this.provider,
    required this.rafraichir,
    required this.ligne,
    required this.ajouter,
    this.entete,
    this.bouton = 'Ajouter',
  });
  final String titre;
  final String vide;
  final ListeProvider<T> provider;
  final Future<void> Function() rafraichir;
  final Widget Function(T) ligne;
  final VoidCallback ajouter;
  final Widget? entete;
  final String bouton;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final error = provider.error;
    final loading = provider.isLoading;
    final items = provider.items;
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: ajouter,
        icon: const Icon(Icons.add),
        label: Text(bouton),
      ),
      body: RefreshIndicator(
        onRefresh: rafraichir,
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
          itemCount:
              1 +
              ((loading || error != null || items.isEmpty) ? 1 : items.length),
          itemBuilder: (_, i) {
            if (i == 0) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          titre,
                          style: theme.textTheme.headlineLarge,
                        ),
                      ),
                      IconButton(
                        onPressed: loading ? null : rafraichir,
                        icon: const Icon(Icons.refresh_rounded),
                        tooltip: 'Actualiser',
                      ),
                    ],
                  ),
                  if (entete != null) ...[const SizedBox(height: 12), entete!],
                  const SizedBox(height: 16),
                ],
              );
            }
            if (loading) {
              return const Padding(
                padding: EdgeInsets.all(48),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            if (error != null || items.isEmpty) {
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 36,
                ),
                child: Column(
                  children: [
                    Icon(
                      error != null
                          ? Icons.cloud_off_outlined
                          : Icons.inbox_outlined,
                      size: 52,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      error ?? vide,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium,
                    ),
                    if (error != null)
                      TextButton(
                        onPressed: rafraichir,
                        child: const Text('Réessayer'),
                      ),
                  ],
                ),
              );
            }
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ligne(items[i - 1]),
            );
          },
        ),
      ),
    );
  }
}

class Ligne extends StatelessWidget {
  const Ligne({
    super.key,
    required this.nom,
    required this.detail,
    required this.icone,
    this.onTap,
    this.onDelete,
  });
  final String nom;
  final String detail;
  final IconData icone;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: Color(0xffe2e7e4)),
    ),
    clipBehavior: Clip.antiAlias,
    child: ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      leading: CircleAvatar(
        backgroundColor: const Color(0xffe1f2eb),
        child: Icon(icone, color: Theme.of(context).colorScheme.primary),
      ),
      title: Text(nom, style: Theme.of(context).textTheme.titleMedium),
      subtitle: Text(detail),
      trailing: onDelete == null
          ? null
          : IconButton(
              tooltip: 'Supprimer $nom',
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
    ),
  );
}
