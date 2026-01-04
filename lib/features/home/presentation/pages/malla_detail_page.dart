import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import 'package:hapza_mobile/features/home/domain/entities/taladro.dart';
import '../../domain/repositories/home_repository.dart';
import '../bloc/taladros_bloc.dart';
import '../bloc/taladros_event.dart';
import '../bloc/taladros_state.dart';

class MallaDetailPage extends StatelessWidget {
  final String unidadMineraId;
  final String faseId;
  final String nivelId;
  final String mallaId;
  final String mallaNombre;

  const MallaDetailPage({
    super.key,
    required this.unidadMineraId,
    required this.faseId,
    required this.nivelId,
    required this.mallaId,
    required this.mallaNombre,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          TaladrosBloc(homeRepository: context.read<HomeRepository>())..add(
            TaladrosRequested(
              unidadMineraId: unidadMineraId,
              faseId: faseId,
              nivelId: nivelId,
              mallaId: mallaId,
            ),
          ),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: Text('Malla: $mallaNombre'),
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
        ),
        body: const _MallaDetailView(),
      ),
    );
  }
}

class _MallaDetailView extends StatefulWidget {
  const _MallaDetailView();

  @override
  State<_MallaDetailView> createState() => _MallaDetailViewState();
}

class _MallaDetailViewState extends State<_MallaDetailView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              labelText: 'Buscar Taladro',
              hintText: 'Ingrese label...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              suffixIcon: IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _searchController.clear();
                  context.read<TaladrosBloc>().add(const TaladrosFiltered(''));
                },
              ),
            ),
            onChanged: (value) {
              context.read<TaladrosBloc>().add(TaladrosFiltered(value));
            },
          ),
        ),
        const _TaladrosFilterChips(),
        const _TaladrosLegend(),
        Expanded(
          child: BlocBuilder<TaladrosBloc, TaladrosState>(
            builder: (context, state) {
              if (state is TaladrosLoading) {
                return const Center(child: CircularProgressIndicator());
              } else if (state is TaladrosError) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.red,
                        size: 48,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Error: ${state.message}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          // Retry logic requires access to initial params
                        },
                        child: const Text('Intentar de nuevo'),
                      ),
                    ],
                  ),
                );
              } else if (state is TaladrosLoaded) {
                if (state.allTaladros.isEmpty) {
                  return const Center(
                    child: Text('No hay taladros disponibles'),
                  );
                }

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16.0,
                        vertical: 12.0,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'Label',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: Colors.grey.shade600,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              'Estados',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: Colors.grey.shade600,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: _TaladrosListView(
                        taladros: state.filteredTaladros,
                      ),
                    ),
                  ],
                );
              }
              return const Center(child: Text('Iniciando...'));
            },
          ),
        ),
      ],
    );
  }
}

class _TaladrosFilterChips extends StatelessWidget {
  const _TaladrosFilterChips();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TaladrosBloc, TaladrosState>(
      builder: (context, state) {
        if (state is! TaladrosLoaded) return const SizedBox.shrink();

        final filters = [
          {'label': 'Perforado', 'color': Colors.green},
          {'label': 'No Perforado', 'color': Colors.amber},
          {'label': 'Agua', 'color': Colors.lightBlue},
          {'label': 'Bloqueado', 'color': Colors.red},
        ];

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Row(
            children: filters.map((filter) {
              final label = filter['label'] as String;
              final color = filter['color'] as Color;
              final isSelected = state.activeFilters.contains(label);

              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: FilterChip(
                  label: Text(
                    label,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.black87,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                  selected: isSelected,
                  onSelected: (bool selected) {
                    context.read<TaladrosBloc>().add(
                      TaladrosFilterToggled(label),
                    );
                  },
                  backgroundColor: Colors.white,
                  selectedColor: color,
                  checkmarkColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(
                      color: isSelected ? color : Colors.grey.shade300,
                    ),
                  ),
                  showCheckmark: true,
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }
}

class _TaladrosLegend extends StatelessWidget {
  const _TaladrosLegend();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TaladrosBloc, TaladrosState>(
      builder: (context, state) {
        if (state is! TaladrosLoaded) return const SizedBox.shrink();

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _LegendItem(
                icon: Icons.hourglass_empty,
                color: Colors.amber,
                label: 'No Perf.',
              ),
              _LegendItem(
                icon: Icons.check_circle,
                color: Colors.green,
                label: 'Perforado',
              ),
              _LegendItem(
                icon: Icons.water_drop,
                color: Colors.lightBlue,
                label: 'Agua',
              ),
              _LegendItem(
                icon: Icons.block,
                color: Colors.red,
                label: 'Bloqueado',
              ),
            ],
          ),
        );
      },
    );
  }
}

class _LegendItem extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;

  const _LegendItem({
    required this.icon,
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade700,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _TaladrosListView extends StatelessWidget {
  final List<Taladro> taladros;

  const _TaladrosListView({required this.taladros});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: ListView.builder(
        itemCount: taladros.length,
        itemBuilder: (context, index) {
          final taladro = taladros[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: Colors.grey.shade200),
            ),
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 12.0,
                horizontal: 16.0,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      taladro.label,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: _buildStateIcons(taladro.estado),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  List<Widget> _buildStateIcons(String estadoRaw) {
    // Normalizar el string de estado
    final estadoLower = estadoRaw.toLowerCase();

    // Helper to check state presence
    bool isPerforado =
        estadoLower.contains('perforado') &&
        !estadoLower.contains('no perforado');
    bool isNoPerforado =
        estadoLower.contains('no perforado') ||
        estadoLower.contains('pendiente') ||
        estadoLower.isEmpty;
    bool isAgua =
        estadoLower.contains('agua') || estadoLower.contains('con agua');
    bool isBloqueado = estadoLower.contains('bloqueado');

    // Define fixed icons order: No Perforado, Perforado, Agua, Bloqueado
    return [
      _buildIcon(
        active: isNoPerforado,
        icon: Icons.hourglass_empty,
        activeColor: Colors.amber,
        tooltip: 'No Perforado',
      ),
      const SizedBox(width: 8),
      _buildIcon(
        active: isPerforado,
        icon: Icons.check_circle,
        activeColor: Colors.green,
        tooltip: 'Perforado',
      ),
      const SizedBox(width: 8),
      _buildIcon(
        active: isAgua,
        icon: Icons.water_drop,
        activeColor: Colors.lightBlue,
        tooltip: 'Con Agua',
      ),
      const SizedBox(width: 8),
      _buildIcon(
        active: isBloqueado,
        icon: Icons.block,
        activeColor: Colors.red,
        tooltip: 'Bloqueado',
      ),
    ];
  }

  Widget _buildIcon({
    required bool active,
    required IconData icon,
    required Color activeColor,
    required String tooltip,
  }) {
    return Tooltip(
      message: active ? tooltip : 'No $tooltip',
      child: Icon(
        icon,
        color: active ? activeColor : Colors.grey.withValues(alpha: 0.3),
        size: 24,
      ),
    );
  }
}
