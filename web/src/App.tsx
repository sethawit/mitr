import { Navigate, Route, Routes } from 'react-router-dom'
import { Shell } from './components/Shell'
import { ChatPage } from './pages/Chat'
import { DashboardPage } from './pages/Dashboard'
import { TeamPage } from './pages/Team'
import { DirectoryPage } from './pages/Directory'
import { OrganizationsPage } from './pages/Organizations'
import { RequestsPage } from './pages/Requests'
import { ShopsPage } from './pages/Shops'

export default function App() {
  return (
    <Shell>
      <Routes>
        <Route path="/" element={<Navigate to="/dashboard" replace />} />
        <Route path="/dashboard" element={<DashboardPage />} />
        <Route path="/team" element={<TeamPage />} />
        <Route path="/requests/:id?" element={<RequestsPage />} />
        <Route path="/shops/:id?" element={<ShopsPage />} />
        <Route path="/chat/:shopId?" element={<ChatPage />} />
        <Route path="/directory/:tab?/:id?" element={<DirectoryPage />} />
        <Route path="/organizations" element={<OrganizationsPage />} />
        <Route path="*" element={<Navigate to="/requests" replace />} />
      </Routes>
    </Shell>
  )
}
