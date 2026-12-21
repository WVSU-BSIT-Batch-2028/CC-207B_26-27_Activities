// Values passed in at build time. Run the app like this:
//
//   flutter run --dart-define=OMDB_KEY=your-key \
//               --dart-define=CMS_SPACE=your-space-id \
//               --dart-define=CMS_TOKEN=your-delivery-token
//
// Or put them in a file and use --dart-define-from-file=cms.json:
//   { "OMDB_KEY": "...", "CMS_SPACE": "...", "CMS_TOKEN": "..." }

/// OMDb needs a free key (omdbapi.com/apikey.aspx). Empty when it was not
/// passed in, and the Movies tab then explains how to pass it instead of
/// searching.
const omdbKey = String.fromEnvironment('OMDB_KEY');

/// Contentful space id and Content Delivery API token (read-only, published
/// entries). Never the Content Management token.
const cmsSpace = String.fromEnvironment('CMS_SPACE');
const cmsToken = String.fromEnvironment('CMS_TOKEN');
const cmsEnvironment = String.fromEnvironment(
  'CMS_ENVIRONMENT',
  defaultValue: 'master',
);

bool get hasOmdbKey => omdbKey.isNotEmpty;
bool get hasCmsConfig => cmsSpace.isNotEmpty && cmsToken.isNotEmpty;
