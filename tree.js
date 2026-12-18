const fs = require('fs')
const path = require('path')

function generateTree (dir, prefix = '') {
  const entries = fs.readdirSync(dir, { withFileTypes: true })
  for (const entry of entries) {
    const fullPath = path.join(dir, entry.name)
    console.log(`${prefix}${entry.name}`)
    if (entry.isDirectory()) {
      generateTree(fullPath, `${prefix}  `)
    }
  }
}

generateTree(process.cwd())
