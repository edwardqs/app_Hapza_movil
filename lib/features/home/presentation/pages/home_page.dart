import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../auth/presentation/pages/login_page.dart';
import '../../domain/entities/fase.dart';
import '../../domain/entities/nivel.dart';
import '../bloc/home_bloc.dart';
import '../bloc/home_event.dart';
import '../bloc/home_state.dart';
import 'package:hapza_mobile/features/home/presentation/pages/malla_detail_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Use models for selection to display names
  Fase? selectedFase;
  Nivel? selectedNivel;

  // Controllers to manage accordion expansion programmatically
  final ExpansibleController _faseController = ExpansibleController();
  final ExpansibleController _nivelController = ExpansibleController();
  final ExpansibleController _mallaController = ExpansibleController();

  // Search Controllers
  final TextEditingController _faseSearchController = TextEditingController();
  final TextEditingController _nivelSearchController = TextEditingController();
  final TextEditingController _mallaSearchController = TextEditingController();

  @override
  void dispose() {
    _faseSearchController.dispose();
    _nivelSearchController.dispose();
    _mallaSearchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Get user from Bloc state
    final authState = context.watch<AuthBloc>().state;
    String userName = 'Usuario';
    String userEmail = '';
    String userId = '';

    if (authState is AuthAuthenticated) {
      userName = authState.user.name;
      userEmail = authState.user.email;
      userId = authState.user.id;
    }

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthInitial) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const LoginPage()),
            (route) => false,
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Hapza Mobile'),
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Color(0xFFCB032D),
                  Color(0xFF6C1D4B),
                  Color(0xFF3C2A5B),
                  Color(0xFF18386B),
                ],
                stops: [0.0, 0.5, 0.8, 1.0],
              ),
            ),
          ),
          foregroundColor: Colors.white,
          actions: [
            if (selectedFase != null)
              IconButton(
                icon: const Icon(Icons.cleaning_services_outlined),
                tooltip: 'Limpiar Selección',
                onPressed: () {
                  setState(() {
                    selectedFase = null;
                    selectedNivel = null;
                  });
                  context.read<HomeBloc>().add(ClearNivelesAndMallas());
                  _faseController.collapse();
                  _nivelController.collapse();
                  _mallaController.collapse();
                },
              ),
            Builder(
              builder: (context) => IconButton(
                icon: const Icon(Icons.menu),
                onPressed: () => Scaffold.of(context).openEndDrawer(),
              ),
            ),
          ],
        ),
        endDrawer: Drawer(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          child: Column(
            children: [
              UserAccountsDrawerHeader(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Color(0xFFCB032D),
                      Color(0xFF6C1D4B),
                      Color(0xFF3C2A5B),
                      Color(0xFF18386B),
                    ],
                    stops: [0.0, 0.5, 0.8, 1.0],
                  ),
                ),
                accountName: Text(
                  userName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                accountEmail: Text(userEmail),
                currentAccountPicture: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Text(
                    userName.isNotEmpty ? userName[0].toUpperCase() : 'A',
                    style: const TextStyle(
                      fontSize: 40,
                      color: AppColors.deepPurple,
                    ),
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.settings),
                title: const Text('Configuración'),
                onTap: () {
                  // Config logic
                },
              ),
              const Spacer(),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.logout, color: AppColors.primary),
                title: const Text(
                  'Cerrar Sesión',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                onTap: () {
                  context.read<AuthBloc>().add(LogoutRequested());
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // --- FASE ACCORDION ---
              // Flow:
              // 1. On expand: Request Fases (Bloc handles cache & timeout).
              // 2. On select: Clear Niveles/Mallas, collapse Fase, expand Nivel.
              _AccordionSection(
                controller: _faseController,
                title: selectedFase != null
                    ? 'FASE: ${selectedFase!.nombre}'
                    : 'FASE',
                isSelected: selectedFase != null,
                onExpansionChanged: (expanded) {
                  if (expanded && userId.isNotEmpty) {
                    context.read<HomeBloc>().add(FasesRequested(userId));
                  }
                },
                content: BlocBuilder<HomeBloc, HomeState>(
                  builder: (context, state) {
                    if (state.isLoadingFases) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (state.error != null && state.fases.isEmpty) {
                      return Text(
                        'Error: ${state.error}',
                        style: const TextStyle(color: Colors.red),
                      );
                    }
                    if (state.fases.isNotEmpty) {
                      return Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(
                              top: 10.0,
                              bottom: 16.0,
                            ),
                            child: TextField(
                              controller: _faseSearchController,
                              decoration: const InputDecoration(
                                labelText: 'Buscar Fase',
                                prefixIcon: Icon(Icons.search),
                                hintText: 'Escribe para filtrar...',
                                isDense: true,
                                contentPadding: EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(10),
                                  ),
                                ),
                              ),
                              onChanged: (value) {
                                setState(() {});
                              },
                            ),
                          ),
                          ...state.fases
                              .where((fase) {
                                final query = _faseSearchController.text
                                    .toLowerCase();
                                return fase.nombre.toLowerCase().contains(
                                  query,
                                );
                              })
                              .map(
                                (fase) => ListTile(
                                  title: Text(fase.nombre),
                                  subtitle: Text(fase.descripcion),
                                  leading: Icon(
                                    Icons.layers,
                                    color: selectedFase?.id == fase.id
                                        ? Colors.green
                                        : AppColors.primary,
                                  ),
                                  selected: selectedFase?.id == fase.id,
                                  onTap: () {
                                    // --- SELECTION FLOW ---
                                    // 1. Update local state
                                    setState(() {
                                      selectedFase = fase;
                                      selectedNivel =
                                          null; // Reset level selection
                                    });

                                    // 2. Clear downstream data in Bloc (Reset Niveles & Mallas)
                                    context.read<HomeBloc>().add(
                                      ClearNivelesAndMallas(),
                                    );

                                    // 3. Collapse current section
                                    _faseController.collapse();

                                    // 4. Request next data (Niveles)
                                    if (userId.isNotEmpty) {
                                      context.read<HomeBloc>().add(
                                        NivelesRequested(userId, fase.id),
                                      );
                                    }

                                    // 5. Expand next section with delay for smooth transition
                                    Future.delayed(
                                      const Duration(milliseconds: 300),
                                      () {
                                        if (mounted) {
                                          _nivelController.expand();
                                        }
                                      },
                                    );
                                  },
                                ),
                              ),
                        ],
                      );
                    }
                    return const Text('Despliega para cargar fases');
                  },
                ),
              ),
              const SizedBox(height: 16),

              // --- NIVEL ACCORDION ---
              // Flow:
              // 1. Dependent on Fase selection.
              // 2. On expand: Logic handled by Fase selection mostly, but can refresh.
              // 3. On select: Clear Mallas, collapse Nivel, expand Malla.
              _AccordionSection(
                controller: _nivelController,
                title: selectedNivel != null
                    ? 'NIVEL: ${selectedNivel!.nombre}'
                    : 'NIVEL',
                isSelected: selectedNivel != null,
                onExpansionChanged: (expanded) {
                  // Optional: Refresh logic on manual expansion if needed
                },
                content: BlocBuilder<HomeBloc, HomeState>(
                  builder: (context, state) {
                    if (selectedFase == null) {
                      return const Text('Primero selecciona una fase');
                    }

                    if (state.isLoadingNiveles) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (state.error != null && state.niveles.isEmpty) {
                      return Text(
                        'Error: ${state.error}',
                        style: const TextStyle(color: Colors.red),
                      );
                    }

                    if (state.niveles.isNotEmpty) {
                      return Column(
                        children: [
                          if (selectedNivel == null)
                            Padding(
                              padding: const EdgeInsets.only(
                                top: 10.0,
                                bottom: 16.0,
                              ),
                              child: TextField(
                                controller: _nivelSearchController,
                                decoration: const InputDecoration(
                                  labelText: 'Buscar Nivel',
                                  prefixIcon: Icon(Icons.search),
                                  hintText: 'Escribe para filtrar...',
                                  isDense: true,
                                  contentPadding: EdgeInsets.symmetric(
                                    vertical: 8,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.all(
                                      Radius.circular(10),
                                    ),
                                  ),
                                ),
                                onChanged: (value) {
                                  setState(() {});
                                },
                              ),
                            ),
                          ...state.niveles
                              .where((nivel) {
                                final query = _nivelSearchController.text
                                    .toLowerCase();
                                return nivel.nombre.toLowerCase().contains(
                                  query,
                                );
                              })
                              .map(
                                (nivel) => ListTile(
                                  title: Text(nivel.nombre),
                                  leading: Icon(
                                    Icons.format_list_numbered,
                                    color: selectedNivel?.id == nivel.id
                                        ? Colors.green
                                        : AppColors.primary,
                                  ),
                                  selected: selectedNivel?.id == nivel.id,
                                  onTap: () {
                                    // --- SELECTION FLOW ---
                                    // 1. Update local state
                                    setState(() {
                                      selectedNivel = nivel;
                                      _mallaSearchController.clear();
                                    });

                                    // 2. Clear downstream data in Bloc (Reset Mallas)
                                    context.read<HomeBloc>().add(ClearMallas());

                                    // 3. Collapse current section
                                    _nivelController.collapse();

                                    // 4. Request next data (Mallas)
                                    if (userId.isNotEmpty &&
                                        selectedFase != null) {
                                      context.read<HomeBloc>().add(
                                        MallasRequested(
                                          userId,
                                          selectedFase!.id,
                                          nivel.id,
                                        ),
                                      );
                                    }

                                    // 5. Expand next section
                                    Future.delayed(
                                      const Duration(milliseconds: 300),
                                      () {
                                        if (mounted) {
                                          _mallaController.expand();
                                        }
                                      },
                                    );
                                  },
                                ),
                              ),
                        ],
                      );
                    }

                    // Fallback if no loading, no error, no data
                    return const Text(
                      'No hay niveles disponibles o cargando...',
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),

              // --- MALLA ACCORDION ---
              _AccordionSection(
                controller: _mallaController,
                title: 'MALLA',
                onExpansionChanged: (expanded) {
                  // Manual expansion logic if needed
                },
                content: BlocBuilder<HomeBloc, HomeState>(
                  builder: (context, state) {
                    if (selectedNivel == null) {
                      return const Text('Primero selecciona un nivel');
                    }

                    if (state.isLoadingMallas) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (state.error != null && state.mallas.isEmpty) {
                      return Text(
                        'Error: ${state.error}',
                        style: const TextStyle(color: Colors.red),
                      );
                    }

                    if (state.mallas.isNotEmpty) {
                      return Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(
                              top: 10.0,
                              bottom: 16.0,
                            ),
                            child: TextField(
                              controller: _mallaSearchController,
                              decoration: const InputDecoration(
                                labelText: 'Buscar Malla',
                                prefixIcon: Icon(Icons.search),
                                hintText: 'Escribe para filtrar...',
                                isDense: true,
                                contentPadding: EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(10),
                                  ),
                                ),
                              ),
                              onChanged: (value) {
                                setState(() {});
                              },
                            ),
                          ),
                          ...state.mallas
                              .where((malla) {
                                final query = _mallaSearchController.text
                                    .toLowerCase();
                                return malla.nombre.toLowerCase().contains(
                                  query,
                                );
                              })
                              .map(
                                (malla) => ListTile(
                                  title: Text(malla.nombre),
                                  subtitle: Text(malla.descripcion),
                                  leading: const Icon(
                                    Icons.grid_on,
                                    color: AppColors.primary,
                                  ),
                                  onTap: () {
                                    if (userId.isNotEmpty &&
                                        selectedFase != null &&
                                        selectedNivel != null) {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => MallaDetailPage(
                                            unidadMineraId: userId,
                                            faseId: selectedFase!.id,
                                            nivelId: selectedNivel!.id,
                                            mallaId: malla.id,
                                            mallaNombre: malla.nombre,
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                ),
                              ),
                        ],
                      );
                    }

                    return const Center(
                      child: Text('No hay mallas disponibles'),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccordionSection extends StatelessWidget {
  final String title;
  final Widget content;
  final Function(bool)? onExpansionChanged;
  final ExpansibleController? controller;
  final bool isSelected;

  const _AccordionSection({
    required this.title,
    required this.content,
    this.onExpansionChanged,
    this.controller,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: isSelected
            ? Border.all(color: Colors.green.shade400, width: 2)
            : Border.all(color: Colors.grey.shade100),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(
          dividerColor: Colors.transparent,
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: ExpansionTile(
            backgroundColor: Colors.white,
            collapsedBackgroundColor: Colors.white,
            controller: controller,
            onExpansionChanged: onExpansionChanged,
            tilePadding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 12,
            ),
            childrenPadding: EdgeInsets.zero,
            collapsedIconColor: isSelected
                ? Colors.green.shade600
                : AppColors.deepPurple,
            iconColor: AppColors.primary,
            shape: const Border(), // Remove internal border
            collapsedShape: const Border(), // Remove internal collapsed border
            title: Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                letterSpacing: 0.5,
                color: isSelected
                    ? Colors.green.shade600
                    : AppColors.deepPurple,
              ),
            ),
            children: [
              Container(
                width: double.infinity,
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: content,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
