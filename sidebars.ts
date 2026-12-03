import type { SidebarsConfig } from '@docusaurus/plugin-content-docs';

const sidebars: SidebarsConfig = {
  tutorialSidebar: [
    // Getting Started - Clear onboarding path
    {
      type: 'category',
      label: 'Getting Started',
      collapsed: false, // Keep open for new users
      items: [
        'getting-started/quick-start',      // NEW: 5-minute tutorial
        'basics/install',                   // EXISTING: Installation guide
        'getting-started/first-document',   // NEW: Detailed walkthrough
      ],
    },

    // Core Features - Main functionality
    {
      type: 'category',
      label: 'Core Features',
      items: [
        'basics/SimpleDocuments',           // EXISTING: Core document processing
        'basics/PlainOCR',                  // EXISTING: OCR-only processing
        'core/ai-analysis',                 // NEW: AI document analysis and generative tasks
        'core/agent-chat',                  // NEW: Agent chat interface
        'core/agent-sessions',
        'templates/Templates',              // EXISTING: Template management
        'core/schema-generation',           // NEW: AI schema generation
        'core/calculated-fields',           // NEW: Schema calculated fields
        'core/source-locations',            // NEW: Field-level evidence boxes
        'core/extraction-review',
        'core/document-compare',
        'core/track-changes',
        'core/document-layout',
        'core/result-formats',
        'core/object-detection',            // NEW: Model-emitted bounding boxes for image tasks
        'core/map-reduce-extraction',       // NEW: Map-Reduce extraction for large documents
        'reference/pipeline-mode',          // NEW: Pipeline extraction graphs
        'core/client-pipelines',
        'core/knowledge-search',            // NEW: Knowledge base assisted extraction
        'core/date-range-lookup',
        'core/lookup-files',
        'core/contract-analysis',
        'core/contract-analysis-playbooks',
        'core/contract-review',
        'core/playbook-evaluation',
        'core/workbook-normalization',
        'core/batch-processing',            // NEW: Multi-document batch processing
      ],
    },

    // Advanced Features - Power user functionality
    {
      type: 'category',
      label: 'Advanced Features',
      items: [
        'advanced/cases',                   // NEW: Document collections
        'advanced/records-datasets',        // Records datasets and field mapping
        'advanced/records-import',          // Importing records
        'advanced/category-trees',          // Category trees and activation
        'advanced/case-search',             // Case search
        'advanced/classification',          // Classification and matching
        'advanced/case-memo',               // Case memo
        'advanced/case-agent',              // Case agent: chat bound to one case
        'advanced/agent-actions',           // Agent actions and the pending-action inbox
        'advanced/agent-runs',              // Headless agent runs and budgets
        'advanced/case-evals',              // Holdout evaluation and memo A/B
        'advanced/records-classify-app',    // Records and classify in the app
        'advanced/job-management',          // NEW: Job lifecycle and cleanup
        'configuration/Configuration',      // EXISTING: Named configurations
        'advanced/operations',    
        'advanced/pdf-acroform',
        'advanced/page-range',          // NEW: Page range extraction
        'advanced/tracing',                 // EXISTING: LLM tracing
        'advanced/include-current-date',    // NEW: Pass current date to LLM
      ],
    },

    {
      type: 'category',
      label: 'Administration',
      items: [
        'administration/members-and-roles',
        'administration/single-sign-on',
        'administration/bring-your-own-llm',
        'administration/bring-your-own-ocr',
        'administration/bring-your-own-embeddings',
        'administration/model-credentials',
        'administration/integration-connections',
        'administration/azure-marketplace-private-network',
      ],
    },

    // Integration & Best Practices - Removed temporarily
    // TODO: Add integration guides when more specific patterns emerge
    {
      type: 'category',
      label: 'Integrations',
      items: [
        'guides/integration-connections',
        'guides/flow-builder',
        'guides/drive-to-sharepoint',
        'integration/webhooks',
        'integration/submission-portals',
        'integration/managed-workflows',
        'integration/edge-runtimes',
      ],
    },

    // Reference - Technical details
    {
      type: 'category',
      label: 'Reference',
      items: [
        'reference/sdk-methods',            // NEW: Complete SDK reference
        'reference/sdk-method-index',
        'reference/cli-reference',          // NEW: CLI command reference
        'reference/playbook-format',
        'reference/sdk-changelog',
        'reference/billing-credits',
        'reference/error-codes',            // NEW: Error reference
        'reference/limits-quotas',          // NEW: Platform limits
      ],
    },
  ],

  // API Reference - Auto-generated
  apiSidebar: [
    {
      type: 'autogenerated',
      dirName: 'openapi',
    },
  ],
};

export default sidebars;
