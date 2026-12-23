export interface TutorMessage {
  id: string;
  sender: 'user' | 'tutor';
  text: string;
  formula?: string;
}

export interface TutorGuideStep {
  number: string;
  title: string;
  text: string;
}
