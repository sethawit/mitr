import { StrictMode } from 'react'
import { createRoot } from 'react-dom/client'
import { BrowserRouter, Route, Routes } from 'react-router-dom'
import App from './App'
import { installErrorReporting } from './errors'
import { LangProvider, StaffProvider } from './app/context'
import './index.css'
import { PartnerApp } from './partner/PartnerApp'
import { MemorialPage } from './pages/Memorial'
import { SignInPage } from './pages/SignIn'

installErrorReporting()

createRoot(document.getElementById('root')!).render(
  <StrictMode>
    <BrowserRouter>
      <LangProvider>
        <Routes>
          <Route path="/partner/*" element={<PartnerApp />} />
          <Route path="/memorial/:slug" element={<MemorialPage />} />
          <Route
            path="*"
            element={
              <StaffProvider signInScreen={(onToken) => <SignInPage who="staff" onToken={onToken} />}>
                <App />
              </StaffProvider>
            }
          />
        </Routes>
      </LangProvider>
    </BrowserRouter>
  </StrictMode>,
)
