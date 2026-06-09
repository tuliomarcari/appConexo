import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const CoNexoApp());
}

const Color darkGreen = Color(0xFF0B3D2E);
const Color mainGreen = Color(0xFF159F6A);
const Color lightBackground = Color(0xFFF5F7FA);
const Color cardBorder = Color(0xFFDDE4EE);
const Color textDark = Color(0xFF07172D);
const Color textMuted = Color(0xFF61728A);

class CoNexoApp extends StatelessWidget {
  const CoNexoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CoNexo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: lightBackground,
        colorScheme: ColorScheme.fromSeed(
          seedColor: darkGreen,
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: darkGreen,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF8FAFC),
          hintStyle: const TextStyle(color: Color(0xFF9AABC0)),
          labelStyle: const TextStyle(
            color: textDark,
            fontWeight: FontWeight.w600,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: cardBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: cardBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: mainGreen, width: 2),
          ),
        ),
      ),
      home: const MainScreen(),
    );
  }
}

class Project {
  final String companyName;
  final String uf;
  final String city;
  final String niche;
  final String description;
  final String investment;
  final String equity;
  final String contact;

  const Project({
    required this.companyName,
    required this.uf,
    required this.city,
    required this.niche,
    required this.description,
    required this.investment,
    required this.equity,
    required this.contact,
  });

  Map<String, dynamic> toMap() {
    return {
      'companyName': companyName,
      'uf': uf,
      'city': city,
      'niche': niche,
      'description': description,
      'investment': investment,
      'equity': equity,
      'contact': contact,
    };
  }

  factory Project.fromMap(Map<String, dynamic> map) {
    return Project(
      companyName: map['companyName'] ?? '',
      uf: map['uf'] ?? '',
      city: map['city'] ?? '',
      niche: map['niche'] ?? '',
      description: map['description'] ?? '',
      investment: map['investment'] ?? '',
      equity: map['equity'] ?? '',
      contact: map['contact'] ?? '',
    );
  }
}

class Idea {
  final String niche;
  final String title;
  final String description;

  const Idea({
    required this.niche,
    required this.title,
    required this.description,
  });

  Map<String, dynamic> toMap() {
    return {
      'niche': niche,
      'title': title,
      'description': description,
    };
  }

  factory Idea.fromMap(Map<String, dynamic> map) {
    return Idea(
      niche: map['niche'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
    );
  }
}

class LocalStorage {
  static const String projectsKey = 'conexo_projects';
  static const String ideasKey = 'conexo_ideas';

  static Future<List<Project>> loadProjects() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList(projectsKey);

    if (data == null || data.isEmpty) {
      return [
        const Project(
          companyName: 'Doceria da Ana',
          uf: 'SP',
          city: 'Marília',
          niche: 'Alimentação',
          description:
              'Pequeno negócio de doces artesanais que busca investimento para comprar equipamentos e aumentar a produção.',
          investment: '5000',
          equity: '10',
          contact: 'ana@email.com',
        ),
      ];
    }

    return data.map((item) => Project.fromMap(jsonDecode(item))).toList();
  }

  static Future<void> saveProjects(List<Project> projects) async {
    final prefs = await SharedPreferences.getInstance();
    final data = projects.map((project) => jsonEncode(project.toMap())).toList();
    await prefs.setStringList(projectsKey, data);
  }

  static Future<List<Idea>> loadIdeas() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList(ideasKey);

    if (data == null || data.isEmpty) {
      return [
        const Idea(
          niche: 'Educação',
          title: 'Curso rápido para pequenos empreendedores',
          description:
              'Uma plataforma simples com aulas curtas sobre vendas, finanças e divulgação para microempreendedores.',
        ),
      ];
    }

    return data.map((item) => Idea.fromMap(jsonDecode(item))).toList();
  }

  static Future<void> saveIdeas(List<Idea> ideas) async {
    final prefs = await SharedPreferences.getInstance();
    final data = ideas.map((idea) => jsonEncode(idea.toMap())).toList();
    await prefs.setStringList(ideasKey, data);
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedIndex = 0;
  List<Project> projects = [];
  List<Idea> ideas = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final loadedProjects = await LocalStorage.loadProjects();
    final loadedIdeas = await LocalStorage.loadIdeas();

    setState(() {
      projects = loadedProjects;
      ideas = loadedIdeas;
      loading = false;
    });
  }

  Future<void> addProject(Project project) async {
    setState(() {
      projects.add(project);
    });

    await LocalStorage.saveProjects(projects);
  }

  Future<void> deleteProject(int index) async {
    setState(() {
      projects.removeAt(index);
    });

    await LocalStorage.saveProjects(projects);
  }

  Future<void> addIdea(Idea idea) async {
    setState(() {
      ideas.add(idea);
    });

    await LocalStorage.saveIdeas(ideas);
  }

  Future<void> deleteIdea(int index) async {
    setState(() {
      ideas.removeAt(index);
    });

    await LocalStorage.saveIdeas(ideas);
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      const HomeScreen(),
      ProjectsScreen(
        projects: projects,
        onAddProject: addProject,
        onDeleteProject: deleteProject,
      ),
      IdeasScreen(
        ideas: ideas,
        onAddIdea: addIdea,
        onDeleteIdea: deleteIdea,
      ),
    ];

    if (loading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: darkGreen),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.hexagon, color: mainGreen),
            SizedBox(width: 8),
            Text(
              'CoNexo',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
      body: screens[selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        backgroundColor: darkGreen,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white70,
        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Início',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.business_center),
            label: 'Projetos',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.lightbulb),
            label: 'Ideias',
          ),
        ],
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Widget buildMascot() {
    return Image.asset(
      'assets/images/nex.png',
      height: 230,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          height: 170,
          width: 170,
          decoration: BoxDecoration(
            color: const Color(0xFFE5F3EC),
            borderRadius: BorderRadius.circular(100),
          ),
          child: const Icon(
            Icons.smart_toy,
            size: 90,
            color: darkGreen,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(22),
      child: Column(
        children: [
          const SizedBox(height: 10),
          buildMascot(),
          const SizedBox(height: 22),
          const Text(
            'Aqui, ideias se transformam em crescimento.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 29,
              fontWeight: FontWeight.bold,
              color: textDark,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'A CoNexo conecta microempreendedores a investidores, ajudando pequenos negócios a apresentarem suas ideias de forma simples, organizada e profissional.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: textMuted,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: cardDecoration(),
            child: const Text(
              'Olá! Eu sou o Nex, o mascote da CoNexo. Meu papel é representar a conexão entre quem tem uma ideia e quem deseja investir em novos projetos.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: textDark,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 26),
          const InfoCard(
            icon: Icons.groups,
            title: 'Para empreendedores',
            text:
                'A plataforma ajuda pequenos negócios a divulgarem suas ideias e buscarem apoio para crescer.',
          ),
          SizedBox(height: 14),
          const InfoCard(
            icon: Icons.trending_up,
            title: 'Para investidores',
            text:
                'Investidores podem conhecer projetos reais e encontrar oportunidades de investimento.',
          ),
          SizedBox(height: 14),
          const InfoCard(
            icon: Icons.handshake,
            title: 'Objetivo da CoNexo',
            text:
                'Criar um ambiente onde conhecimento, valores e experiências sejam compartilhados.',
          ),
        ],
      ),
    );
  }
}

class ProjectsScreen extends StatefulWidget {
  final List<Project> projects;
  final Future<void> Function(Project project) onAddProject;
  final Future<void> Function(int index) onDeleteProject;

  const ProjectsScreen({
    super.key,
    required this.projects,
    required this.onAddProject,
    required this.onDeleteProject,
  });

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  final companyController = TextEditingController();
  final ufController = TextEditingController(text: 'SP');
  final cityController = TextEditingController();
  final nicheController = TextEditingController();
  final descriptionController = TextEditingController();
  final investmentController = TextEditingController();
  final equityController = TextEditingController();
  final contactController = TextEditingController();

  @override
  void dispose() {
    companyController.dispose();
    ufController.dispose();
    cityController.dispose();
    nicheController.dispose();
    descriptionController.dispose();
    investmentController.dispose();
    equityController.dispose();
    contactController.dispose();
    super.dispose();
  }

  Future<void> submitProject() async {
    if (companyController.text.trim().isEmpty ||
        ufController.text.trim().isEmpty ||
        cityController.text.trim().isEmpty ||
        nicheController.text.trim().isEmpty ||
        descriptionController.text.trim().isEmpty ||
        investmentController.text.trim().isEmpty ||
        equityController.text.trim().isEmpty ||
        contactController.text.trim().isEmpty) {
      showMessage(context, 'Preencha todos os campos do projeto.');
      return;
    }

    final project = Project(
      companyName: companyController.text.trim(),
      uf: ufController.text.trim().toUpperCase(),
      city: cityController.text.trim(),
      niche: nicheController.text.trim(),
      description: descriptionController.text.trim(),
      investment: investmentController.text.trim(),
      equity: equityController.text.trim(),
      contact: contactController.text.trim(),
    );

    await widget.onAddProject(project);

    companyController.clear();
    ufController.text = 'SP';
    cityController.clear();
    nicheController.clear();
    descriptionController.clear();
    investmentController.clear();
    equityController.clear();
    contactController.clear();

    if (!mounted) return;
    showMessage(context, 'Projeto enviado com sucesso!');
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 850;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PageTitle(
            title: 'Projetos',
            subtitle:
                'Publique seu negócio e conecte-se a investidores na plataforma.',
          ),
          const SizedBox(height: 24),
          isWide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 360, child: buildProjectForm()),
                    const SizedBox(width: 50),
                    Expanded(child: buildProjectList()),
                  ],
                )
              : Column(
                  children: [
                    buildProjectForm(),
                    const SizedBox(height: 24),
                    buildProjectList(),
                  ],
                ),
        ],
      ),
    );
  }

  Widget buildProjectForm() {
    return Container(
      padding: const EdgeInsets.all(26),
      decoration: cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Anunciar projeto',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: textDark,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Preencha os dados do seu negócio. Após envio, ele ficará disponível na lista de projetos.',
            style: TextStyle(color: textMuted, height: 1.5),
          ),
          const SizedBox(height: 24),
          const FieldLabel('Nome da empresa'),
          TextField(
            controller: companyController,
            decoration: const InputDecoration(
              hintText: 'Ex: HealthTech Ltda.',
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              SizedBox(
                width: 90,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const FieldLabel('UF'),
                    TextField(
                      controller: ufController,
                      decoration: const InputDecoration(hintText: 'SP'),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const FieldLabel('Cidade'),
                    TextField(
                      controller: cityController,
                      decoration: const InputDecoration(hintText: 'São Paulo'),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const FieldLabel('Nicho de atuação'),
          TextField(
            controller: nicheController,
            decoration: const InputDecoration(
              hintText: 'Ex: Saúde, Tecnologia, Varejo',
            ),
          ),
          const SizedBox(height: 16),
          const FieldLabel('Descrição do projeto'),
          TextField(
            controller: descriptionController,
            maxLines: 4,
            decoration: const InputDecoration(
              hintText:
                  'Descreva o que sua empresa faz e qual a oportunidade de investimento...',
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const FieldLabel('Captação (R\$)'),
                    TextField(
                      controller: investmentController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(hintText: '0'),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const FieldLabel('Equity (%)'),
                    TextField(
                      controller: equityController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(hintText: '0'),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const FieldLabel('Contato'),
          TextField(
            controller: contactController,
            decoration: const InputDecoration(
              hintText: 'Email ou telefone',
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: submitProject,
              style: greenButtonStyle(),
              child: const Text('Enviar projeto'),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildProjectList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Projetos publicados',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: textDark,
          ),
        ),
        const SizedBox(height: 24),
        if (widget.projects.isEmpty)
          const EmptyState(text: 'Nenhum projeto publicado ainda.')
        else
          ...widget.projects.asMap().entries.map((entry) {
            final index = entry.key;
            final project = entry.value;

            return ProjectCard(
              project: project,
              onDelete: () => widget.onDeleteProject(index),
            );
          }),
      ],
    );
  }
}

class IdeasScreen extends StatefulWidget {
  final List<Idea> ideas;
  final Future<void> Function(Idea idea) onAddIdea;
  final Future<void> Function(int index) onDeleteIdea;

  const IdeasScreen({
    super.key,
    required this.ideas,
    required this.onAddIdea,
    required this.onDeleteIdea,
  });

  @override
  State<IdeasScreen> createState() => _IdeasScreenState();
}

class _IdeasScreenState extends State<IdeasScreen> {
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();

  String selectedNiche = 'Selecione um nicho';

  final List<String> niches = const [
    'Selecione um nicho',
    'Alimentação',
    'Educação',
    'Moda',
    'Saúde',
    'Serviços',
    'Tecnologia',
    'Varejo',
  ];

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> submitIdea() async {
    if (selectedNiche == 'Selecione um nicho' ||
        titleController.text.trim().isEmpty ||
        descriptionController.text.trim().isEmpty) {
      showMessage(context, 'Preencha todos os campos da ideia.');
      return;
    }

    final idea = Idea(
      niche: selectedNiche,
      title: titleController.text.trim(),
      description: descriptionController.text.trim(),
    );

    await widget.onAddIdea(idea);

    setState(() {
      selectedNiche = 'Selecione um nicho';
    });

    titleController.clear();
    descriptionController.clear();

    if (!mounted) return;
    showMessage(context, 'Ideia enviada com sucesso!');
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 850;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PageTitle(
            title: 'Ideias',
            subtitle:
                'Proponha soluções e valide conceitos com a comunidade CoNexo.',
          ),
          const SizedBox(height: 24),
          isWide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 360, child: buildIdeaForm()),
                    const SizedBox(width: 50),
                    Expanded(child: buildIdeasList()),
                  ],
                )
              : Column(
                  children: [
                    buildIdeaForm(),
                    const SizedBox(height: 24),
                    buildIdeasList(),
                  ],
                ),
        ],
      ),
    );
  }

  Widget buildIdeaForm() {
    return Container(
      padding: const EdgeInsets.all(26),
      decoration: cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Nova sugestão',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: textDark,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Compartilhe uma ideia de negócio ou solução para um nicho específico.',
            style: TextStyle(color: textMuted, height: 1.5),
          ),
          const SizedBox(height: 24),
          const FieldLabel('Nicho'),
          DropdownButtonFormField<String>(
            value: selectedNiche,
            items: niches.map((niche) {
              return DropdownMenuItem(
                value: niche,
                child: Text(niche),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                selectedNiche = value!;
              });
            },
          ),
          const SizedBox(height: 16),
          const FieldLabel('Título da ideia'),
          TextField(
            controller: titleController,
            decoration: const InputDecoration(
              hintText: 'Um nome claro e direto',
            ),
          ),
          const SizedBox(height: 16),
          const FieldLabel('Descrição'),
          TextField(
            controller: descriptionController,
            maxLines: 5,
            decoration: const InputDecoration(
              hintText:
                  'Explique o problema que resolve, o público-alvo e por que acredita nessa ideia...',
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: submitIdea,
              style: greenButtonStyle(),
              child: const Text('Enviar ideia'),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildIdeasList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Ideias aprovadas',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: textDark,
          ),
        ),
        const SizedBox(height: 24),
        if (widget.ideas.isEmpty)
          const EmptyState(text: 'Nenhuma ideia enviada ainda.')
        else
          ...widget.ideas.asMap().entries.map((entry) {
            final index = entry.key;
            final idea = entry.value;

            return IdeaCard(
              idea: idea,
              onDelete: () => widget.onDeleteIdea(index),
            );
          }),
      ],
    );
  }
}

class ProjectCard extends StatelessWidget {
  final Project project;
  final VoidCallback onDelete;

  const ProjectCard({
    super.key,
    required this.project,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(24),
      decoration: cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ChipTag(text: project.niche.toUpperCase()),
              const Spacer(),
              Text(
                '${project.city}, ${project.uf}'.toLowerCase(),
                style: const TextStyle(color: textMuted, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            project.companyName,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: textDark,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            project.description,
            style: const TextStyle(
              color: textDark,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          const Divider(color: cardBorder),
          const SizedBox(height: 12),
          Row(
            children: [
              MetricBox(title: 'Captação', value: 'R\$ ${project.investment}'),
              const SizedBox(width: 24),
              MetricBox(title: 'Equity', value: '${project.equity}%'),
              const Spacer(),
              OutlinedButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) {
                      return AlertDialog(
                        title: Text(project.companyName),
                        content: Text(
                          'Contato informado pelo empreendedor:\n\n${project.contact}',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Fechar'),
                          ),
                        ],
                      );
                    },
                  );
                },
                child: const Text('Contato'),
              ),
              const SizedBox(width: 10),
              OutlinedButton(
                onPressed: onDelete,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.redAccent),
                ),
                child: const Text('Excluir'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class IdeaCard extends StatelessWidget {
  final Idea idea;
  final VoidCallback onDelete;

  const IdeaCard({
    super.key,
    required this.idea,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 360,
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(24),
      decoration: cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ChipTag(text: idea.niche.toUpperCase()),
              const Spacer(),
              IconButton(
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline),
                color: textMuted,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            idea.title,
            style: const TextStyle(
              fontSize: 20,
              color: textDark,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            idea.description,
            style: const TextStyle(
              color: textDark,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          const Divider(color: cardBorder),
        ],
      ),
    );
  }
}

class InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String text;

  const InfoCard({
    super.key,
    required this.icon,
    required this.title,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: cardDecoration(),
      child: Row(
        children: [
          Container(
            height: 54,
            width: 54,
            decoration: BoxDecoration(
              color: const Color(0xFFE5F3EC),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: darkGreen, size: 30),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: textDark,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  text,
                  style: const TextStyle(color: textMuted, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PageTitle extends StatelessWidget {
  final String title;
  final String subtitle;

  const PageTitle({
    super.key,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w900,
            color: textDark,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          subtitle,
          style: const TextStyle(
            color: textMuted,
            fontSize: 16,
          ),
        ),
      ],
    );
  }
}

class FieldLabel extends StatelessWidget {
  final String text;

  const FieldLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          color: textDark,
          fontSize: 12,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

class ChipTag extends StatelessWidget {
  final String text;

  const ChipTag({
    super.key,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFE0F5EC),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: mainGreen,
          fontWeight: FontWeight.bold,
          fontSize: 12,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class MetricBox extends StatelessWidget {
  final String title;
  final String value;

  const MetricBox({
    super.key,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.toUpperCase(),
          style: const TextStyle(
            fontSize: 12,
            color: textMuted,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            color: textDark,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

class EmptyState extends StatelessWidget {
  final String text;

  const EmptyState({
    super.key,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: cardDecoration(),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(color: textMuted),
      ),
    );
  }
}

BoxDecoration cardDecoration() {
  return BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(18),
    border: Border.all(color: cardBorder),
    boxShadow: const [
      BoxShadow(
        color: Color(0x08000000),
        blurRadius: 12,
        offset: Offset(0, 4),
      ),
    ],
  );
}

ButtonStyle greenButtonStyle() {
  return ElevatedButton.styleFrom(
    backgroundColor: mainGreen,
    foregroundColor: Colors.white,
    padding: const EdgeInsets.symmetric(vertical: 18),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
    ),
    textStyle: const TextStyle(
      fontWeight: FontWeight.bold,
      fontSize: 15,
    ),
  );
}

void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: darkGreen,
    ),
  );
}