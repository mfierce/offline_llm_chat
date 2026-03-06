import 'package:flutter/material.dart';

// ─── Chat Message ────────────────────────────────────────────────────────────

class ChatMessage {
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final bool isStreaming;
  final MessageStatus status;

  ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.isStreaming = false,
    this.status = MessageStatus.sent,
  });

  ChatMessage copyWith({
    String? text,
    bool? isStreaming,
    MessageStatus? status,
  }) {
    return ChatMessage(
      id: id,
      text: text ?? this.text,
      isUser: isUser,
      timestamp: timestamp,
      isStreaming: isStreaming ?? this.isStreaming,
      status: status ?? this.status,
    );
  }
}

enum MessageStatus { sending, sent, error, searching }

// ─── Chat Session ─────────────────────────────────────────────────────────────

class ChatSession {
  final String id;
  String title;
  final DateTime createdAt;
  final List<ChatMessage> messages;
  final IconData icon;

  ChatSession({
    required this.id,
    required this.title,
    required this.createdAt,
    List<ChatMessage>? messages,
    this.icon = Icons.chat_bubble_outline_rounded,
  }) : messages = messages ?? [];

  bool get isEmpty => messages.isEmpty;
}

// ─── LLM Model ───────────────────────────────────────────────────────────────

class LlmModel {
  final String id;
  final String name;
  final String paramSize;
  final String quantization;
  final String fileSizeGb;
  final bool isLoaded;

  const LlmModel({
    required this.id,
    required this.name,
    required this.paramSize,
    required this.quantization,
    required this.fileSizeGb,
    this.isLoaded = false,
  });

  String get displayName => '$name ($paramSize)';
}

final List<LlmModel> availableModels = [
  const LlmModel(
    id: 'llama3-8b',
    name: 'Llama 3',
    paramSize: '8B',
    quantization: 'Q4_K_M',
    fileSizeGb: '4.7 GB',
    isLoaded: true,
  ),
  const LlmModel(
    id: 'llama3-70b',
    name: 'Llama 3',
    paramSize: '70B',
    quantization: 'Q4_K_M',
    fileSizeGb: '39 GB',
  ),
  const LlmModel(
    id: 'mistral-7b',
    name: 'Mistral',
    paramSize: '7B',
    quantization: 'Q5_K_M',
    fileSizeGb: '4.8 GB',
  ),
  const LlmModel(
    id: 'phi3-mini',
    name: 'Phi-3 Mini',
    paramSize: '3.8B',
    quantization: 'Q4_K_M',
    fileSizeGb: '2.2 GB',
  ),
  const LlmModel(
    id: 'gemma2-9b',
    name: 'Gemma 2',
    paramSize: '9B',
    quantization: 'Q4_K_M',
    fileSizeGb: '5.4 GB',
  ),
];
