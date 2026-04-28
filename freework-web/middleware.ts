// middleware.ts
import { NextResponse } from 'next/server';
import type { NextRequest } from 'next/server';

// Temporarily disable all middleware checks for testing
export function middleware(request: NextRequest) {
  // Allow all requests - no redirects
  return NextResponse.next();
}

export const config = {
  matcher: [], // Empty array means no routes are matched
};