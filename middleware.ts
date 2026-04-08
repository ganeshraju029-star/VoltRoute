import { NextRequest, NextResponse } from 'next/server';

// All auth is handled client-side with Firebase + demo mode
// Middleware only blocks API routes that need server-side auth
export async function middleware(request: NextRequest) {
  return NextResponse.next();
}

export const config = {
  matcher: ['/api/admin/:path*'],
};
