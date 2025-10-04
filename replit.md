# ExecutiveAI Pro - Premium Business AI Assistant Platform

## Overview

ExecutiveAI Pro is a comprehensive business intelligence and AI assistant platform for enterprise clients. It offers a premium dashboard for managing client interactions, scheduling, conversation analysis, and integration with various business tools. This multi-tenant SaaS platform, built with React and Express, focuses on luxury design aesthetics while delivering powerful business functionality. It enables clients to manage customer interactions, view analytics, schedule appointments, and configure integrations with tools like Google Calendar, WhatsApp Business, and meeting platforms, alongside integrated Trello/Notion-like workspace management.

## Recent Changes

**October 4, 2025 - Workspace Permanently Added to Navigation**
- ✅ Added `/workspace` route to App.tsx with NotionLayout component
- ✅ Added "Workspace" link to HeaderNavigation (desktop) with Layers icon
- ✅ Added "Workspace" link to BottomNav (mobile) with Layers icon
- ✅ Workspace now permanently appears between "Calendário" and "Configurações" in navigation
- ✅ Full integration of Notion-style pages + Trello-style Kanban + Database views
- ✅ All workspace features confirmed working: Pages (30+ block types), Kanban boards, Database views
- **IMPORTANT**: Workspace is now part of the core application and will be included in all exports

**October 4, 2025 - Kanban Label System - Fully Customizable**
- Implemented fully customizable label system for Kanban boards (like Trello - not hardcoded)
- Added `labels` field to Board type in notionStore with proper TypeScript typing
- Created store actions: `addBoardLabel`, `updateBoardLabel`, `deleteBoardLabel` with automatic cascade
- Labels stored at board level ensure changes cascade to all cards using that label
- Rewrote CardLabelsSection to use store-based labels with 25-color Trello-style palette
- Fixed label creation to return the created label, preventing detached label objects
- Added Playwright E2E testing framework and comprehensive test suite for labels
- Fixed unrelated bug: card.dueDate handling to support both Date objects and ISO strings
- All tests passed - label system is production ready
- Architect reviewed and approved all changes with PASS status

**October 4, 2025 - Workspace Kanban Integration Fix**
- Fixed NotionLayout.tsx: Corrected import from wrong Index component (login page) to proper Board component from kanban
- Fixed Board.tsx and KanbanList.tsx: Changed UI component imports from relative paths to alias paths (@/components/ui/*)
- Created src/data/mockData.ts: Centralized re-export file for defaultLabels and defaultMembers
- Added filterSidebarOpen state to NotionLayout for proper Board filter sidebar control
- Comprehensive testing confirmed all workspace features operational: Boards (Kanban), Pages (30+ block types), Databases (11 views)
- Workspace now displays consistent header navigation matching other pages (Dashboard, Análise, Clientes, etc.)
- Architect reviewed and approved all changes with PASS status

**October 4, 2025 - GitHub Import Setup & Replit Configuration - Completed**
- Recovered and imported project from GitHub (repository: https://github.com/daviaa12dd/clara1)
- Restored missing source files (src/ and server/ directories) from fresh clone
- Node.js 20 already installed with all npm dependencies
- **Replit Environment Configuration:**
  - Created comprehensive .gitignore for Node.js projects
  - Updated package.json to use `npx concurrently` for Replit compatibility
  - Configured Vite with proper host settings (0.0.0.0:5000) and HMR clientPort for Replit proxy
  - Updated backend to use localhost (not 0.0.0.0) as per Replit best practices
  - Updated Vite proxy to target localhost:3001 for backend API calls
- **Workflow Configuration:**
  - Configured "Server" workflow: `npm run dev` (runs frontend and backend concurrently)
  - Frontend: Vite on port 5000 with webview output
  - Backend: Express on port 3001 (dev) / 5000 (prod) using localhost
  - Proper proxy setup for /api, /auth, /credentials, /health routes
- **Deployment Configuration:**
  - Deployment target: VM (for stateful automation and WebSocket support)
  - Build command: `npm run build`
  - Run command: `npm start` (production mode on port 5000)
- **Verified Functionality:**
  - ✅ Frontend running successfully on port 5000
  - ✅ Backend running successfully on port 3001
  - ✅ Google Calendar integration working (5 events fetched)
  - ✅ Supabase connection working for tenant_a
  - ✅ Dashboard displays correctly with premium dark theme
  - ✅ Automation system initialized and running
  - ✅ All navigation routes functional
  - ✅ Mock data fallback working when credentials not configured
- Import completed successfully and project is ready for production deployment

## Critical Configuration - Workspace Integration

**⚠️ IMPORTANT: The Workspace must always be included in the application**

The Workspace feature (Notion + Trello integration) is a core component of this application and is configured in the following files:

1. **src/App.tsx**: Contains the `/workspace` route with NotionLayout component
2. **src/components/HeaderNavigation.tsx**: Contains "Workspace" navigation link with Layers icon
3. **src/components/BottomNav.tsx**: Contains mobile "Workspace" navigation link
4. **src/components/notion/NotionLayout.tsx**: Main workspace layout component
5. **src/pages/notion/NotionIndex.tsx**: Workspace page component

**Verification Checklist** (use this when setting up the project):
- [ ] Workspace link appears in the header navigation between "Calendário" and "Configurações"
- [ ] Workspace route (`/workspace`) is registered in App.tsx
- [ ] All workspace components are present in src/components/notion/ and src/components/kanban/
- [ ] NotionLayout is imported and used in App.tsx

If the Workspace is missing after an import/export, these are the exact changes needed (see "Recent Changes" section above for details).

## User Preferences

Preferred communication style: Simple, everyday language.

## System Architecture

### Frontend Architecture
The frontend uses **React 18 with TypeScript**, featuring a component-based architecture. It leverages Radix UI with shadcn/ui for consistent design, Tailwind CSS for styling with a luxury dark theme, React Router v6 for navigation, React Context API for authentication, React Query for server state, and Zustand for workspace state. Form handling is managed by React Hook Form with Zod validation.

### Backend Architecture
The backend is a **RESTful API** built with Express.js. It uses JWT-based authentication with bcrypt, custom authentication middleware, and a client tenant mapping system for multi-tenancy. Routes are organized into modules, and environment configuration supports both development and production.

### Data Layer
A **hybrid data architecture** is implemented, utilizing Supabase (PostgreSQL) as the primary production database and JSON-based mock data for development. Custom hooks manage data access, ensuring type safety with TypeScript interfaces.

### Authentication & Authorization
The **JWT-based authentication system** supports multi-client isolation, configurable login credentials via environment variables, secure token handling, and role-based access (Admin, Viewer).

### Integration Architecture
A **plugin-based integration system** allows for:
- Google Workspace (Calendar, Meet)
- WhatsApp Business (Evolution API)
- Extensible third-party API credential management
- Per-client integration settings with status tracking

### Deployment Strategy
The application is designed for **Replit deployment**, supporting concurrent development with separate client and server processes, and a single-process production build that serves static files and the API. It features automatic environment detection and optimized static asset serving.

### UI/UX Decisions
The platform features a luxury dark theme with gold accents, utilizing Radix UI and shadcn/ui for accessible and consistent components, styled with Tailwind CSS. The design prioritizes a premium aesthetic.

### Feature Specifications
Key features include:
- Client interaction management
- Meeting scheduling and analysis
- Analytics dashboards
- Integrated workspace management (Kanban boards, Notion-style pages, databases)

## External Dependencies

### Core Framework Dependencies
- **React 18**: Frontend framework
- **Express.js**: Backend web framework
- **TypeScript**: Type safety across the stack

### UI and Styling
- **Radix UI**: Accessible component primitives
- **Tailwind CSS**: Utility-first CSS framework
- **Lucide React**: Icon library
- **Class Variance Authority**: Type-safe styling variants

### Data Management
- **Supabase**: Primary database and backend services
- **React Query**: Server state management
- **Zod**: Schema validation

### Authentication & Security
- **bcryptjs**: Password hashing
- **jsonwebtoken**: JWT token generation and verification
- **CORS**: Cross-origin resource sharing

### Workspace Management
- **Zustand**: State management for workspace features
- **DOMPurify**: HTML sanitization for rich text

### Charts and Visualization
- **Recharts**: Charting library for analytics