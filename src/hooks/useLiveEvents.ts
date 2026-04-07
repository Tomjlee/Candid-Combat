import { useQuery } from '@tanstack/react-query';
import { eventsService } from '../services/eventsService';

export function useLiveEvents() {
  return useQuery({
    queryKey: ['events', 'home'],
    queryFn: () => eventsService.getHomeSections()
  });
}
