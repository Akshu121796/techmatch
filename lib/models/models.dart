import 'package:flutter/material.dart';

class Student {
  final int id;
  final String name;
  final String initials;
  final Color color;
  final String domain;
  final List<String> skills;
  final String bio;
  final String project;
  final String github;
  final String linkedin;
  final String experience;

  const Student({
    required this.id,
    required this.name,
    required this.initials,
    required this.color,
    required this.domain,
    required this.skills,
    required this.bio,
    required this.project,
    required this.github,
    required this.linkedin,
    required this.experience,
  });

  ChatMatch toMatch({String? lastMsg, String? time, int unread = 0}) {
    return ChatMatch(
      id: id,
      name: name,
      initials: initials,
      color: color,
      domain: domain,
      lastMsg: lastMsg ?? 'You matched! Say hello 👋',
      time: time ?? 'just now',
      unread: unread,
    );
  }
}

class Mentor {
  final int id;
  final String name;
  final String initials;
  final Color color;
  final String role;
  final String domain;
  final List<String> skills;
  final String bio;
  final String mentoring;
  final String linkedin;

  const Mentor({
    required this.id,
    required this.name,
    required this.initials,
    required this.color,
    required this.role,
    required this.domain,
    required this.skills,
    required this.bio,
    required this.mentoring,
    required this.linkedin,
  });
}

class ChatMatch {
  final int id;
  final String name;
  final String initials;
  final Color color;
  final String domain;
  final String lastMsg;
  final String time;
  final int unread;

  const ChatMatch({
    required this.id,
    required this.name,
    required this.initials,
    required this.color,
    required this.domain,
    required this.lastMsg,
    required this.time,
    required this.unread,
  });
}

class ChatMessage {
  final bool fromMe;
  final String text;
  ChatMessage({required this.fromMe, required this.text});
}

// ── Static Data ──
class AppData {
  static const List<Student> students = [
    Student(id: 1, name: 'Aryan Mehta', initials: 'AM', color: Color(0xFF7C3AED), domain: 'AI/ML', skills: ['Python', 'TensorFlow', 'NLP'], bio: 'Final year CS student obsessed with NLP. Building a legal-doc summariser for my capstone.', project: 'LexAI – Legal Document Summariser', github: 'aryanm', linkedin: 'aryanm', experience: 'Intermediate'),
    Student(id: 2, name: 'Priya Sharma', initials: 'PS', color: Color(0xFF0EA5E9), domain: 'Web Dev', skills: ['React', 'Node.js', 'MongoDB'], bio: 'Full-stack dev who loves building products people actually use. Open to hackathon teams!', project: 'DevBoard – Team Project Tracker', github: 'priya', linkedin: 'priyas', experience: 'Intermediate'),
    Student(id: 3, name: 'Rahul Nair', initials: 'RN', color: Color(0xFF22C55E), domain: 'Data Science', skills: ['Pandas', 'SQL', 'Tableau'], bio: 'Data nerd. Love turning raw datasets into decisions. Looking for a team for SIH.', project: 'CityPulse – Urban Mobility Analytics', github: 'rahul', linkedin: 'rahulnair', experience: 'Beginner'),
    Student(id: 4, name: 'Sneha Kulkarni', initials: 'SK', color: Color(0xFFF59E0B), domain: 'AI/ML', skills: ['PyTorch', 'Computer Vision', 'Docker'], bio: 'CV researcher exploring real-time object detection on edge devices.', project: 'EdgeVision – Lightweight CV for IoT', github: 'sneha', linkedin: 'snehak', experience: 'Advanced'),
    Student(id: 5, name: 'Dev Patel', initials: 'DP', color: Color(0xFFEF4444), domain: 'Web Dev', skills: ['Vue', 'GraphQL', 'AWS'], bio: 'Cloud-native dev. Shipped 3 SaaS products. Looking for co-founders or teammates.', project: 'CloudCast – Real-time Analytics SaaS', github: 'devp', linkedin: 'devpatel', experience: 'Advanced'),
    Student(id: 6, name: 'Meera Iyer', initials: 'MI', color: Color(0xFF8B5CF6), domain: 'Data Science', skills: ['Spark', 'Kafka', 'Python'], bio: 'Big data enthusiast building streaming pipelines. Interested in fintech problems.', project: 'FinStream – Real-time Fraud Detection', github: 'meerai', linkedin: 'meerai', experience: 'Intermediate'),
  ];

  static const List<Mentor> mentors = [
    Mentor(id: 1, name: 'Dr. Anita Rao', initials: 'AR', color: Color(0xFF6366F1), role: 'Senior ML Engineer @ Google', domain: 'AI/ML', skills: ['Deep Learning', 'MLOps', 'Research'], bio: '10+ years in production ML. Love mentoring students who want to ship real AI products.', mentoring: 'Project guidance, research direction, career advice', linkedin: 'anitarao'),
    Mentor(id: 2, name: 'Vikram Joshi', initials: 'VJ', color: Color(0xFF0891B2), role: 'Engineering Lead @ Razorpay', domain: 'Web Dev', skills: ['System Design', 'React', 'Go'], bio: 'Built systems at scale for millions of users. Happy to review architecture and code.', mentoring: 'System design, code reviews, interview prep', linkedin: 'vikramj'),
    Mentor(id: 3, name: 'Kavya Reddy', initials: 'KR', color: Color(0xFF059669), role: 'Data Scientist @ Flipkart', domain: 'Data Science', skills: ['ML', 'A/B Testing', 'Analytics'], bio: 'Applied DS with a product mindset. Helped 20+ students land data roles.', mentoring: 'DS problem framing, career transition, stats', linkedin: 'kavyar'),
  ];

  static const List<Map<String, String>> faqs = [
    {'q': 'How does the matching system work?', 'a': 'TechMatch uses a swipe system. Swipe right to express interest, left to skip. If both users swipe right, it\'s a match and a chat opens automatically.'},
    {'q': 'Are mentors part of the swipe system?', 'a': 'No — mentors are discovered via the Find a Mentor listing. Students send mentorship requests, and mentors accept or decline from their dashboard.'},
    {'q': 'Can I filter profiles by domain?', 'a': 'Yes! Use the domain filter chips above the card stack to show only AI/ML, Web Dev, or Data Science profiles.'},
    {'q': 'What happens when I match?', 'a': 'A chat room opens instantly. You can message your match to discuss project ideas, plan team roles, or schedule a call.'},
    {'q': 'How do I switch to Mentor mode?', 'a': 'Use the Student/Mentor toggle in the bottom nav to switch views. Mentors get a dedicated dashboard with Discover Students, Requests, and Mentees tabs.'},
  ];
}
