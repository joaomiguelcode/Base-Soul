import React from 'react'
import ReactDOM from 'react-dom/client'
import App from './app'
import './styles/global.css'
import { Toaster } from 'react-hot-toast'
import { QueryClient, QueryClientProvider } from '@tanstack/react-query'
import { VisibilityProvider } from './providers/Visibility'
import { BrowserRouter } from 'react-router-dom'

const queryClient = new QueryClient({
  defaultOptions: {
    queries: {
      refetchOnMount: true,
      refetchOnWindowFocus: false,
      refetchOnReconnect: false,
      retry: 1,
      staleTime: 5 * 60 * 1000,
      gcTime: 10 * 60 * 1000, // Tempo que os dados ficam em cache mesmo quando não há componentes ativos
    }
  }
})

ReactDOM.createRoot(document.getElementById('root')!).render(
  <React.StrictMode>
    <QueryClientProvider client={queryClient}>
      <BrowserRouter>
        <VisibilityProvider>
          <App />
          <Toaster />
        </VisibilityProvider>
      </BrowserRouter>
    </QueryClientProvider>
  </React.StrictMode>,
)
