import { useComments } from './useComments';

export function useEventComments(eventId: string) {
  return useComments(eventId);
}
