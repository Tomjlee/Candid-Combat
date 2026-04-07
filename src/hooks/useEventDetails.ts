import { useQuery } from '@tanstack/react-query';
import { eventsService } from '../services/eventsService';

export function useEventDetails(eventId: string) {
  return useQuery({
    queryKey: ['events', 'detail', eventId],
    queryFn: async () => {
      const [event, bouts, updates] = await Promise.all([
        eventsService.fetchEventById(eventId),
        eventsService.fetchEventBouts(eventId),
        eventsService.fetchEventUpdates(eventId)
      ]);
      return { event, bouts, updates };
    },
    enabled: Boolean(eventId)
  });
}
