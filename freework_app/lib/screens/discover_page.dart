import 'package:flutter/material.dart';

class DiscoverPage extends StatelessWidget {
  const DiscoverPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9), // Lighter background for premium feel
      appBar: AppBar(
        title: const Text(
          'Discover',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E1B4B),
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1E1B4B)),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Color(0xFF1E1B4B)),
            onPressed: () {
              // Search functionality
            },
          ),
          IconButton(
            icon: const Icon(Icons.filter_list, color: Color(0xFF1E1B4B)),
            onPressed: () {
              // Filter functionality
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Premium Header
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'DAILY',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2.0,
                            color: Colors.indigo.shade900,
                          ),
                        ),
                        Text(
                          'FEATURED\nPROJECTS',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            height: 1.1,
                            color: Colors.indigo.shade900,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Text(
                            'AUGUST',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.indigo.shade400,
                            ),
                          ),
                          Text(
                            '28',
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w900,
                              color: Colors.indigo.shade900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.0),
                child: Text(
                  'Discover a curated selection of standout projects, showcasing fresh ideas and creative solutions.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.blueGrey,
                    height: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              
              // Projects Carousel
              SizedBox(
                height: 480,
                child: PageView.builder(
                  itemCount: 5,
                  controller: PageController(viewportFraction: 0.85),
                  itemBuilder: (context, index) {
                    final projects = [
                      {
                        'title': 'Freelance Video Editor for Social Media Campaign',
                        'location': '2930 Bicetown Road, Montreal',
                        'description': 'The project involves editing raw clips into 30-60 second videos, adding captions, transitions, and light effects.',
                        'interests': 329,
                        'image': 'https://images.unsplash.com/photo-1516321318423-f06f85e504b3?w=800&q=80',
                      },
                      {
                        'title': 'Mobile App UI/UX Designer Needed',
                        'location': 'Online, Algeria',
                        'description': 'Looking for a creative UI/UX designer to create stunning mobile app interfaces for a fintech startup.',
                        'interests': 245,
                        'image': 'https://images.unsplash.com/photo-1581291518633-83b4ebd1d83e?w=800&q=80',
                      },
                      {
                        'title': 'Full Stack Web Developer',
                        'location': 'Algiers, Algeria',
                        'description': 'Build a complete e-commerce platform with Laravel and React. Experience with payment integration required.',
                        'interests': 512,
                        'image': 'https://images.unsplash.com/photo-1498050108023-c5249f4df085?w=800&q=80',
                      },
                      {
                        'title': 'Digital Marketing Specialist',
                        'location': 'Oran, Algeria',
                        'description': 'Manage social media campaigns and SEO optimization for multiple clients across various industries.',
                        'interests': 189,
                        'image': 'https://images.unsplash.com/photo-1432888498266-38ffec3eaf0a?w=800&q=80',
                      },
                      {
                        'title': 'Content Writer - Tech Articles',
                        'location': 'Remote',
                        'description': 'Write engaging technical articles about programming, AI, and software development trends.',
                        'interests': 97,
                        'image': 'https://images.unsplash.com/photo-1455390582262-044cdead277a?w=800&q=80',
                      },
                    ];
                    return ProjectPremiumCard(
                      title: projects[index]['title'] as String,
                      location: projects[index]['location'] as String,
                      description: projects[index]['description'] as String,
                      interests: projects[index]['interests'] as int,
                      imageUrl: projects[index]['image'] as String,
                    );
                  },
                ),
              ),
              const SizedBox(height: 40),
              
              // Top Talents Header with View All
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'TOP TALENTS',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2.0,
                        color: Colors.indigo,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        // Navigate to all freelancers
                      },
                      child: const Text(
                        'View All',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF6366F1),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              
              // Freelancers Horizontal List
              SizedBox(
                height: 240,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.only(left: 24),
                  itemCount: 8,
                  itemBuilder: (context, index) {
                    final freelancers = [
                      {'name': 'Tarek Rezgui', 'specialization': 'Senior UI/UX Designer', 'rating': 4.9, 'avatar': 'https://i.pravatar.cc/150?u=1'},
                      {'name': 'Yasmine Benali', 'specialization': 'Full Stack Developer', 'rating': 4.8, 'avatar': 'https://i.pravatar.cc/150?u=2'},
                      {'name': 'Karim Boudiaf', 'specialization': 'Video Editor', 'rating': 4.7, 'avatar': 'https://i.pravatar.cc/150?u=3'},
                      {'name': 'Lina Merad', 'specialization': 'Content Writer', 'rating': 4.9, 'avatar': 'https://i.pravatar.cc/150?u=4'},
                      {'name': 'Sofiane Kaci', 'specialization': 'Digital Marketer', 'rating': 4.6, 'avatar': 'https://i.pravatar.cc/150?u=5'},
                      {'name': 'Amira Said', 'specialization': 'Mobile Developer', 'rating': 4.8, 'avatar': 'https://i.pravatar.cc/150?u=6'},
                      {'name': 'Rachid Ouali', 'specialization': 'Data Scientist', 'rating': 4.9, 'avatar': 'https://i.pravatar.cc/150?u=7'},
                      {'name': 'Nadia Cherif', 'specialization': 'Graphic Designer', 'rating': 4.7, 'avatar': 'https://i.pravatar.cc/150?u=8'},
                    ];
                    return FreelancerPremiumCard(
                      name: freelancers[index]['name'] as String,
                      specialization: freelancers[index]['specialization'] as String,
                      rating: freelancers[index]['rating'] as double,
                      avatarUrl: freelancers[index]['avatar'] as String,
                    );
                  },
                ),
              ),
              const SizedBox(height: 40),
              
              // Categories Section
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.0),
                child: Text(
                  'POPULAR CATEGORIES',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2.0,
                    color: Colors.indigo,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 2.5,
                  children: [
                    _buildCategoryCard('Web Development', Icons.code, 45),
                    _buildCategoryCard('Mobile Apps', Icons.phone_android, 32),
                    _buildCategoryCard('Design', Icons.design_services, 38),
                    _buildCategoryCard('Marketing', Icons.campaign, 27),
                    _buildCategoryCard('Writing', Icons.edit, 24),
                    _buildCategoryCard('Video', Icons.videocam, 19),
                  ],
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryCard(String title, IconData icon, int projectCount) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF6366F1).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: const Color(0xFF6366F1)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E1B4B),
                  ),
                ),
                Text(
                  '$projectCount projects',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.blueGrey,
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

class ProjectPremiumCard extends StatelessWidget {
  final String title;
  final String location;
  final String description;
  final int interests;
  final String imageUrl;

  const ProjectPremiumCard({
    super.key,
    required this.title,
    required this.location,
    required this.description,
    required this.interests,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Project Image
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            child: Image.network(
              imageUrl,
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  height: 200,
                  color: Colors.grey.shade200,
                  child: const Center(
                    child: Icon(Icons.image_not_supported, size: 40, color: Colors.grey),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E1B4B),
                    height: 1.3,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, size: 16, color: Colors.blueGrey),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        location,
                        style: const TextStyle(fontSize: 12, color: Colors.blueGrey),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black54,
                    height: 1.4,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.star_outline, size: 18, color: Colors.amber),
                        const SizedBox(width: 4),
                        Text(
                          '$interests interests',
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    ElevatedButton(
                      onPressed: () {
                        // Handle apply action
                        _showApplyDialog(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF3730A3),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        elevation: 0,
                      ),
                      child: const Text('Apply'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showApplyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Apply for Project'),
        content: const Text(
          'To apply for this project, please sign in or create an account first.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushReplacementNamed(context, '/login');
            },
            child: const Text('Sign In'),
          ),
        ],
      ),
    );
  }
}

class FreelancerPremiumCard extends StatelessWidget {
  final String name;
  final String specialization;
  final double rating;
  final String avatarUrl;

  const FreelancerPremiumCard({
    super.key,
    required this.name,
    required this.specialization,
    required this.rating,
    required this.avatarUrl,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Navigate to freelancer profile
        _showFreelancerProfile(context);
      },
      child: Container(
        width: 160,
        margin: const EdgeInsets.only(right: 16, bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 35,
              backgroundImage: NetworkImage(avatarUrl),
              child: const Icon(Icons.person, size: 35, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            Text(
              name,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E1B4B),
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              specialization,
              style: const TextStyle(fontSize: 11, color: Colors.blueGrey),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.star, color: Colors.amber, size: 14),
                const SizedBox(width: 4),
                Text(
                  rating.toString(),
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 4),
                Text(
                  '(${(rating * 20).toInt()}+)',
                  style: const TextStyle(fontSize: 10, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF6366F1).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Available',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF6366F1),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showFreelancerProfile(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Specialization: $specialization'),
            const SizedBox(height: 8),
            Text('Rating: $rating ★'),
            const SizedBox(height: 16),
            const Text(
              'To contact this freelancer and view their full profile, please sign in or create an account.',
              style: TextStyle(fontSize: 13),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushReplacementNamed(context, '/login');
            },
            child: const Text('Sign In'),
          ),
        ],
      ),
    );
  }
}