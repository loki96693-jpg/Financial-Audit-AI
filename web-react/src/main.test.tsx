import { afterEach, describe, expect, it, vi } from 'vitest';
import { cleanup, render, screen } from '@testing-library/react';
import { App } from './main';

afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
});

describe('Financial Audit AI web dashboard', () => {
  it('renders the dashboard and reports a healthy API connection', async () => {
    vi.stubGlobal('fetch', vi.fn().mockResolvedValue({
      ok: true,
      json: async () => ({ status: 'ok' }),
    }));

    render(<App />);

    expect(screen.getByText('ศูนย์ควบคุมการตรวจสอบ')).toBeTruthy();
    expect(await screen.findByText('API: เชื่อมต่อได้')).toBeTruthy();
  });

  it('shows a disconnected state when the API health check fails', async () => {
    vi.stubGlobal('fetch', vi.fn().mockResolvedValue({ ok: false }));

    render(<App />);

    expect(await screen.findByText('API: ยังไม่เชื่อมต่อ')).toBeTruthy();
  });
});
