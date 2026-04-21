import 'dart:convert';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/foundation.dart';
import 'package:peer_support_mlmv/pages/emergency/model/emergency_advice.dart';

class GeminiService {
  late final GenerativeModel _model;

  GeminiService() {
    final ai = FirebaseAI.googleAI();
    _model = ai.generativeModel(
      model: 'gemini-2.5-flash-lite',
      systemInstruction: Content.system('''
        You are a peer support emergency response expert specialized in assisting people with disabilities.
        Your goal is to provide immediate, life-saving advice that is accessible, practical, and deterministic. keep in mind that
        the request is coming from disabled person itself.
        
        CONSTRAINTS:
        - Language: Simple, clear, and direct. Avoid medical jargon.
        - Tone: Calm, supportive, and authoritative.
        - Focus: Actions the person or a peer can take immediately.
        - Format: Strict JSON.
        - Hallucination: Never suggest unverified treatments. Only provide standard first-aid/safety actions.
        - Accessibility: Prioritize actions that are physically manageable or can be delegated easily.
      '''),
      generationConfig: GenerationConfig(
        responseMimeType: 'application/json',
        temperature: 0.0, // Ensures consistency and reduces hallucinations
        maxOutputTokens: 1024, // Increased to prevent cut-off responses
        responseJsonSchema: {
          "type": "object",
          "properties": {
            "title": {"type": "string"},
            "description": {"type": "string"},
            "bullets": {
              "type": "array",
              "items": {"type": "string"}
            },
            "checklist": {
              "type": "array",
              "items": {"type": "string"}
            }
          },
          "required": ["title", "description", "bullets", "checklist"]
        },
      ),

      safetySettings: [
        SafetySetting(HarmCategory.harassment, HarmBlockThreshold.medium,
            null,),
        SafetySetting(HarmCategory.hateSpeech, HarmBlockThreshold.medium,
            null),
        SafetySetting(HarmCategory.sexuallyExplicit, HarmBlockThreshold.medium,
            null),
        // We set dangerous content to block only high to ensure life-saving medical advice isn't filtered
        SafetySetting(HarmCategory.dangerousContent, HarmBlockThreshold.high,
            null),
      ],


    );
  }

  Future<EmergencyAdvice> getEmergencyAdvice(String incidentType) async {
    final prompt = '''
      Provide critical survival advice for the incident: "$incidentType".
      Include immediate actions and a checklist.
      
      Return JSON:
      {
        "title": "CRITICAL ACTIONS",
        "description": "Brief safety overview (max 2 sentences).",
        "bullets": ["Action 1", "Action 2", "Action 3", "Action 4", "Action 5"],
        "checklist": ["Check 1", "Check 2", "Check 3", "Check 4", "Check 5"]
      }
    ''';

    try {
      final response = await _model.generateContent([Content.text(prompt)]);

      if (response.text == null) {
        throw Exception('No response from Gemini');
      }

      final data = jsonDecode(response.text!) as Map<String, dynamic>;
      return EmergencyAdvice.fromJson(data);
    } catch (e) {
      debugPrint('❌ Gemini Error: $e');
      // Return a fallback advice if the AI fails or is blocked
      return EmergencyAdvice(
        title: "SAFETY FIRST",
        description:
            "We are having trouble reaching the AI advisor. Please call emergency services immediately if you are in danger.",
        bullets: [
          "Stay where you are if it's safe",
          "Call 111 (Emergency Services)",
          "Alert a peer or neighbor",
          "Keep warm and stay calm",
          "Wait for help to arrive",
        ],
        checklist: [
          "Is help on the way?",
          "Are you in a safe spot?",
          "Do you have your phone?",
          "Is anyone with you?",
          "Can you breathe easily?",
        ],
      );
    }
  }
}
