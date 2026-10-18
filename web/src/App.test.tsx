import { render, screen, waitFor, within } from '@testing-library/react'
import userEvent from '@testing-library/user-event'
import { MemoryRouter } from 'react-router-dom'
import { beforeEach, describe, expect, it } from 'vitest'
import App from './App'
import { AppProvider } from './app/context'
import { MockRepository } from './data/mockRepository'

beforeEach(() => localStorage.clear())

const renderAt = (path: string, repo = new MockRepository({ storage: null, replyDelay: () => 0 })) => {
  render(
    <MemoryRouter initialEntries={[path]}>
      <AppProvider repo={repo}>
        <App />
      </AppProvider>
    </MemoryRouter>,
  )
  return repo
}

describe('admin console', () => {
  it('filters requests by patient name as you type', async () => {
    renderAt('/requests')
    await screen.findByTestId('request-req-001')
    await userEvent.type(screen.getByRole('searchbox'), 'มยุรี')
    await waitFor(() => expect(screen.queryByTestId('request-req-001')).toBeNull())
    expect(screen.getByTestId('request-req-004')).toBeInTheDocument()
  })

  it('opens a request, starts it, and links to the shop with a call button', async () => {
    const repo = renderAt('/requests/req-002')
    await userEvent.click(await screen.findByRole('button', { name: /เริ่มดำเนินการ/ }))
    await waitFor(async () => expect((await repo.getRequest('req-002'))?.status).toBe('in_progress'))

    await userEvent.click(screen.getAllByRole('link', { name: /วัดศานติธรรม/ })[0])
    const call = await screen.findByTestId('shop-call')
    expect(call).toHaveAttribute('href', 'tel:024113087')
  })

  it('chats with a shop and shows its reply', async () => {
    renderAt('/chat/fd-01')
    const input = await screen.findByRole('textbox', { name: /พิมพ์ข้อความ/ })
    await userEvent.type(input, 'ยืนยันอาหารวันเสาร์ค่ะ{enter}')
    const box = screen.getByTestId('messages')
    expect(await within(box).findByText('ยืนยันอาหารวันเสาร์ค่ะ')).toBeInTheDocument()
    expect(await within(box).findByText(/150 ท่าน|มังสวิรัติ/)).toBeInTheDocument()
  })

  it('shows a therapy booking that waits for the passing, linked to the therapist', async () => {
    renderAt('/requests/req-008')
    expect(await screen.findByTestId('therapy-status')).toHaveTextContent('รอเริ่ม')
    const links = await screen.findAllByRole('link', { name: /คุณณิชา วัฒนกุล/ })
    await userEvent.click(links[0])
    expect(await screen.findByTestId('shop-call')).toHaveAttribute('href', 'tel:024126630')
    expect(screen.getAllByText('จต. 0418').length).toBeGreaterThan(0)
  })

  it("shows the patient's funeral wishes with the order", async () => {
    renderAt('/requests/req-002')
    const prefs = await screen.findByTestId('order-prefs')
    expect(prefs).toHaveTextContent('ลาวดวงเดือน')
    expect(prefs).toHaveTextContent('ตามประเพณี')
  })
})
