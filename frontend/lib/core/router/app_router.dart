import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:cvunic_frontend/features/auth/domain/auth_provider.dart';
import 'package:cvunic_frontend/features/auth/presentation/login_screen.dart';
import 'package:cvunic_frontend/features/auth/presentation/register_screen.dart';
import 'package:cvunic_frontend/features/profile/presentation/profile_edit_screen.dart';
import 'package:cvunic_frontend/features/experience/presentation/experience_list_screen.dart';
import 'package:cvunic_frontend/features/education/presentation/education_list_screen.dart';
import 'package:cvunic_frontend/features/skills/presentation/skill_list_screen.dart';
import 'package:cvunic_frontend/features/resume/presentation/screens/resume_preview_screen.dart';
import 'package:cvunic_frontend/core/constants/app_constants.dart';

/// Application router configuration
class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppConstants.routeLogin,
    redirect: (context, state) {
      final authProvider = context.read<AuthProvider>();
      final isAuthenticated = authProvider.isAuthenticated;
      final isAuthRoute = state.uri.path == AppConstants.routeLogin ||
          state.uri.path == AppConstants.routeRegister;

      // Redirect to home if authenticated and trying to access auth routes
      if (isAuthenticated && isAuthRoute) {
        return AppConstants.routeHome;
      }

      // Redirect to login if not authenticated and trying to access protected routes
      if (!isAuthenticated && !isAuthRoute) {
        return AppConstants.routeLogin;
      }

      return null; // No redirect needed
    },
    routes: [
      GoRoute(
        path: AppConstants.routeLogin,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppConstants.routeRegister,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppConstants.routeHome,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/profile/edit',
        builder: (context, state) => const ProfileEditScreen(),
      ),
      GoRoute(
        path: '/experiences',
        builder: (context, state) => const ExperienceListScreen(),
      ),
      GoRoute(
        path: '/education',
        builder: (context, state) => const EducationListScreen(),
      ),
      GoRoute(
        path: '/skills',
        builder: (context, state) => const SkillListScreen(),
      ),
      GoRoute(
        path: '/resume/:slug',
        name: 'resume-preview',
        builder: (context, state) {
          final slug = state.pathParameters['slug']!;
          return ResumePreviewScreen(slug: slug);
        },
      ),
    ],
  );
}

/// Temporary home screen - will be implemented fully later
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('CVUNIC'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => context.push('/profile/edit'),
            tooltip: 'Editar Perfil',
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authProvider.logout();
            },
            tooltip: 'Sair',
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.check_circle_outline,
                size: 100,
                color: Colors.green,
              ),
              const SizedBox(height: 24),
              Text(
                'Welcome, ${user?.name ?? "User"}!',
                style: Theme.of(context).textTheme.displaySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                user?.email ?? '',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 8),
              if (user?.slug != null)
                Text(
                  'Your profile: cvunic.com/${user!.slug}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.blue,
                      ),
                ),
              const SizedBox(height: 48),
              
              // Navigation Cards
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 16,
                runSpacing: 16,
                children: [
                  _NavigationCard(
                    icon: Icons.person,
                    title: 'Editar Perfil',
                    subtitle: 'Informações pessoais',
                    onTap: () => context.push('/profile/edit'),
                  ),
                  _NavigationCard(
                    icon: Icons.work,
                    title: 'Experiências',
                    subtitle: 'Histórico profissional',
                    onTap: () => context.push('/experiences'),
                  ),
                  _NavigationCard(
                    icon: Icons.school,
                    title: 'Educação',
                    subtitle: 'Formação acadêmica',
                    onTap: () => context.push('/education'),
                  ),
                  _NavigationCard(
                    icon: Icons.stars,
                    title: 'Habilidades',
                    subtitle: 'Skills e competências',
                    onTap: () => context.push('/skills'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavigationCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _NavigationCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160,
      height: 140,
      child: Card(
        elevation: 3,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 48, color: Theme.of(context).primaryColor),
                const SizedBox(height: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
