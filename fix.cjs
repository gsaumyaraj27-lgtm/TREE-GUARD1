const fs = require('fs');
const fix = (file, replaces) => {
  let content = fs.readFileSync(file, 'utf8');
  replaces.forEach(([search, replace]) => { content = content.replace(search, replace); });
  fs.writeFileSync(file, content);
};

fix('src/App.tsx', [
  [/import React, \{ useState \} from 'react';/g, "import { useState } from 'react';"],
  [/import \{ UserRole \} from '\.\/lib\/mockData';/g, "import type { UserRole } from './lib/mockData';"]
]);

fix('src/components/layout/Layout.tsx', [
  [/import React from 'react';\r?\n/g, ''],
  [/import \{ UserRole \} from '\.\.\/\.\.\/lib\/mockData';/g, "import type { UserRole } from '../../lib/mockData';"]
]);

fix('src/lib/mockData.ts', [
  [/import \{ addDays, subDays \}/g, "import { subDays }"]
]);

fix('src/pages/AdminCenter.tsx', [
  [/import React, \{ useState \} from 'react';/g, "import { useState } from 'react';"],
  [/import \{ MOCK_TREES, Tree \} from '\.\.\/lib\/mockData';/g, "import { MOCK_TREES } from '../lib/mockData';"]
]);

fix('src/pages/Dashboard.tsx', [
  [/import React, \{ useMemo \} from 'react';/g, "import { useMemo } from 'react';"]
]);

fix('src/pages/LandingPage.tsx', [
  [/import React from 'react';\r?\n/g, '']
]);

fix('src/pages/TreeMap.tsx', [
  [/import React from 'react';\r?\n/g, ''],
  [/import \{ MOCK_TREES, TreeStatus \} from '\.\.\/lib\/mockData';/g, "import { MOCK_TREES } from '../lib/mockData';\nimport type { TreeStatus } from '../lib/mockData';"]
]);

fix('src/pages/TreeProfile.tsx', [
  [/import React, \{ useEffect, useState \} from 'react';/g, "import { useEffect, useState } from 'react';"],
  [/import \{ MOCK_TREES, Tree, generateMockSensorData, SensorData \}/g, "import { MOCK_TREES, generateMockSensorData } from '../lib/mockData';\nimport type { Tree, SensorData }"]
]);

fix('src/pages/TreeScanner.tsx', [
  [/import React, \{ useEffect, useRef, useState \} from 'react';/g, "import { useEffect, useRef, useState } from 'react';"],
  [/Camera, Upload, QrCode as QrIcon, Printer, Download, Plus/g, "Upload, Printer, Download, Plus"],
  [/import \{ MOCK_TREES \} from '\.\.\/lib\/mockData';\r?\n/g, ''],
  [/\(error\)/g, '(_error)']
]);
