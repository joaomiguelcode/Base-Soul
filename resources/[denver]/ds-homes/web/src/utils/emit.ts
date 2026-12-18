import { isEnvBrowser } from "./misc";
import { useQuery, useMutation, useQueryClient } from "@tanstack/react-query";

export async function trigger<T = any>(
  eventName: string,
  data?: any,
  mockData?: T
): Promise<T> {
  const options = {
    method: "post",
    body: JSON.stringify(data),
  };

  if (isEnvBrowser() && mockData) return mockData;

  const resourceName = (window as any).GetParentResourceName
    ? (window as any).GetParentResourceName()
    : "nui-frame-app";

  const resp = await fetch(`https://${resourceName}/${eventName}`, options);

  const respFormatted = await resp.json();

  return respFormatted;
}

export const fetchNui = trigger;

// Hook para usar emits com useQuery
export function emit<T = any>(
  eventName: string,
  data?: any,
  mockData?: T,
  options?: {
    enabled?: boolean;
    refetchInterval?: number;
    staleTime?: number;
  }
) {
  return useQuery({
    queryKey: [eventName, data],
    queryFn: () => trigger<T>(eventName, data, mockData),
    enabled: options?.enabled ?? true,
    refetchInterval: options?.refetchInterval,
    staleTime: options?.staleTime,
  });
}

export function useEmitMutation<T = any>(
  eventName: string,
  options?: {
    onSuccess?: (data: T) => void;
    onError?: (error: Error) => void;
  }
) {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: (data?: any) => trigger<T>(eventName, data),
    onSuccess: (data) => {
      queryClient.invalidateQueries({ queryKey: [eventName] });
      options?.onSuccess?.(data);
    },
    onError: options?.onError,
  });
}
