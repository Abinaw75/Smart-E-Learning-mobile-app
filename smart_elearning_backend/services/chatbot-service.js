/**
 * Chatbot Service for Video Student Questions
 * 
 * Features:
 * - OpenAI API integration for student questions
 * - Video context awareness
 * - Chat history support
 */

const OpenAI = require('openai');

// Lazy-load OpenAI to avoid errors when API key is missing
let openai = null;

function getOpenAIClient() {
  if (!openai) {
    if (!process.env.OPENAI_API_KEY) {
      throw new Error('OpenAI API key not configured. Set OPENAI_API_KEY environment variable.');
    }
    openai = new OpenAI({
      apiKey: process.env.OPENAI_API_KEY,
    });
  }
  return openai;
}

/**
 * Generate AI response for student video questions
 * @param {string} videoTitle - Title of the video
 * @param {string} videoDescription - Description of the video
 * @param {string} studentQuestion - Student's question
 * @param {Array<Object>} chatHistory - Previous chat messages for context
 * @returns {Promise<string>} AI response
 */
async function getAIResponseForVideoQuestion(
  videoTitle,
  videoDescription,
  studentQuestion,
  chatHistory = []
) {
  try {
    console.log(`🤖 Processing student question for video: ${videoTitle}`);

    // Build system context
    const systemContext = `You are a helpful educational assistant for a video learning platform. 
The student is watching a video titled "${videoTitle}". 
Video description: ${videoDescription}.
Your role is to help students understand the video content better by answering their questions clearly and concisely.
Keep responses focused on the video topic and limit them to 2-3 paragraphs for clarity.`;

    // Build messages array with chat history
    const messages = [
      {
        role: 'system',
        content: systemContext,
      },
      ...chatHistory,
      {
        role: 'user',
        content: studentQuestion,
      },
    ];

    // Call OpenAI API
    const openaiClient = getOpenAIClient();
    const completion = await openaiClient.chat.completions.create({
      model: 'gpt-3.5-turbo',
      messages: messages,
      temperature: 0.7,
      max_tokens: 500,
    });

    const aiResponse = completion.choices[0].message.content.trim();
    console.log(`✓ Generated response (${aiResponse.length} characters)`);

    return aiResponse;
  } catch (error) {
    console.error('❌ Error generating AI response:', error.message);
    throw new Error(
      `Failed to generate response: ${error.message}`
    );
  }
}

/**
 * Validate if question is relevant to video learning
 * @param {string} question - Student's question
 * @returns {boolean} True if question seems relevant
 */
function isRelevantQuestion(question) {
  const keywords = [
    'what',
    'how',
    'why',
    'explain',
    'understand',
    'mean',
    'help',
    'confused',
    'clarify',
    'example',
    'can',
    'could',
    'would',
    'question',
  ];

  const lowerQuestion = question.toLowerCase();
  return keywords.some((keyword) =>
    lowerQuestion.includes(keyword)
  );
}

module.exports = {
  getAIResponseForVideoQuestion,
  isRelevantQuestion,
};
