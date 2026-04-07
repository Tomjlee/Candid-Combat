import type { NativeStackScreenProps } from '@react-navigation/native-stack';

export type RootStackParamList = {
  MainTabs: undefined;
  EventDetail: { eventId: string };
  Auth: undefined;
};

export type MainTabParamList = {
  Home: undefined;
  Following: undefined;
};

export type EventDetailProps = NativeStackScreenProps<RootStackParamList, 'EventDetail'>;
