import { Navigate, Route, Routes } from 'react-router-dom'
import { Shell } from './components/Shell'
import { ChatPage } from './pages/Chat'
import { RequestsPage } from './pages/Requests'
import { ShopsPage } from './pages/Shops'

export default function App() {
  return (
    <Shell>
      <Routes>
        <Route path="/" element={<Navigate to="/requests" replace />} />
        <Route path="/requests/:id?" element={<RequestsPage />} />
        <Route path="/shops/:id?" element={<ShopsPage />} />
        <Route path="/chat/:shopId?" element={<ChatPage />} />
        <Route path="*" element={<Navigate to="/requests" replace />} />
      </Routes>
    </Shell>
  )
}
