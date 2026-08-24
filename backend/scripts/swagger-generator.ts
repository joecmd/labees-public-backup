import { Project, SyntaxKind } from 'ts-morph';

const project = new Project({
  tsConfigFilePath: 'tsconfig.json',
});

// 1. Process validations
const validationFiles = project.getSourceFiles('src/**/*.validations.ts');
for (const file of validationFiles) {
  if (file.getBaseName() === 'auth.validations.ts') continue;

  const exports = file.getExportedDeclarations();
  for (const [name, declarations] of exports) {
    if (name.endsWith('Schema')) {
      for (const decl of declarations) {
        if (decl.getKind() === SyntaxKind.VariableDeclaration) {
          const varDecl = decl.asKindOrThrow(SyntaxKind.VariableDeclaration);
          const init = varDecl.getInitializer();
          // Check if already has .openapi
          if (init && !init.getText().includes('.openapi(')) {
            const schemaName = name.replace('Schema', 'Request');
            const capitalizedName = schemaName.charAt(0).toUpperCase() + schemaName.slice(1);
            init.replaceWithText(`${init.getText()}.openapi('${capitalizedName}')`);
          }
        }
      }
    }
  }
}

// 2. Process routes
const routeFiles = project.getSourceFiles('src/**/*.routes.ts');
for (const file of routeFiles) {
  // skip auth.routes.ts as it's already done
  if (file.getBaseName() === 'auth.routes.ts') continue;

  let addedRegistry = false;

  const statements = file.getStatements();
  // We need to iterate carefully since we modify the AST
  const expressionsToProcess: any[] = [];

  for (const statement of statements) {
    if (statement.getKind() === SyntaxKind.ExpressionStatement) {
      const exprStmt = statement.asKindOrThrow(SyntaxKind.ExpressionStatement);
      const callExpr = exprStmt.getExpressionIfKind(SyntaxKind.CallExpression);
      if (callExpr) {
        const propAccess = callExpr.getExpressionIfKind(SyntaxKind.PropertyAccessExpression);
        if (propAccess) {
          const methodName = propAccess.getName();
          if (['get', 'post', 'put', 'patch', 'delete'].includes(methodName)) {
            expressionsToProcess.push({ statement: exprStmt, callExpr, methodName });
          }
        }
      }
    }
  }

  // Iterate backwards to avoid messing up line numbers if we were inserting raw text (ts-morph handles this mostly, but it's safer)
  for (let i = expressionsToProcess.length - 1; i >= 0; i--) {
    const { statement, callExpr, methodName } = expressionsToProcess[i];
    
    const args = callExpr.getArguments();
    if (args.length < 2) continue;
    
    const pathArg = args[0];
    if (pathArg.getKind() !== SyntaxKind.StringLiteral) continue;
    
    const rawPath = pathArg.getText().replace(/['"]/g, '');
    const pathStr = rawPath === '/' ? '' : rawPath;
    
    // Determine the prefix based on filename. e.g., category.routes.ts -> /categories
    const fileName = file.getBaseNameWithoutExtension(); // e.g., category.routes
    let prefix = fileName.split('.')[0]; // category
    if (!prefix.endsWith('s')) prefix += 's'; // categories
    // Map prefix names better for well-known modules
    if (prefix === 'admins') prefix = 'admin';
    if (prefix === 'admin-helps') prefix = 'admin-help';
    if (prefix === 'issues') prefix = 'order-issues';
    
    let fullPath = `/${prefix}${pathStr}`;
    
    // Look for validateBody inside arguments
    let schemaRef = '';
    for (const arg of args) {
      if (arg.getKind() === SyntaxKind.CallExpression) {
        const ce = arg.asKindOrThrow(SyntaxKind.CallExpression);
        if (ce.getExpression().getText() === 'validateBody') {
          const valArgs = ce.getArguments();
          if (valArgs.length > 0) {
            schemaRef = valArgs[0].getText();
          }
        }
      }
    }

    let registryText = `registry.registerPath({\n` +
      `  method: '${methodName}',\n` +
      `  path: '${fullPath.replace(/:([a-zA-Z]+)/g, '{$1}')}',\n` +
      `  tags: ['${prefix.charAt(0).toUpperCase() + prefix.slice(1)}'],\n` +
      `  responses: { 200: { description: 'Success' } },\n`;
      
    if (schemaRef) {
      registryText += `  request: { body: { content: { 'application/json': { schema: ${schemaRef} } } } },\n`;
    }
    registryText += `});\n`;
    
    statement.replaceWithText(`${registryText}${statement.getText()};`);
    addedRegistry = true;
  }
  
  if (addedRegistry) {
    const importDecl = file.getImportDeclaration(decl => decl.getModuleSpecifierValue() === '@/lib/swagger');
    if (!importDecl) {
      file.addImportDeclaration({
        namedImports: ['registry'],
        moduleSpecifier: '@/lib/swagger'
      });
    }
  }
}

project.saveSync();
console.log('Swagger generation completed!');
