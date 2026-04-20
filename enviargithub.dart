import 'dart:io';

void main() async {
  print('=============================================');
  print('  AGENTE INTERACTIVO PARA ENVIAR A GITHUB');
  print('=============================================\n');

  // 1. Pedir el link del repositorio
  stdout.write('1. Introduce el link del nuevo repositorio de GitHub (o presiona Enter para omitir si ya está configurado): ');
  String? repoLink = stdin.readLineSync();

  // 2. Pedir el mensaje del commit
  stdout.write('2. Introduce el mensaje del commit: ');
  String? commitMessage = stdin.readLineSync();
  while (commitMessage == null || commitMessage.trim().isEmpty) {
    stdout.write('El mensaje del commit no puede estar vacío. Introdúcelo de nuevo: ');
    commitMessage = stdin.readLineSync();
  }

  // 3. Establecer la rama
  stdout.write('3. Introduce el nombre de la rama (presiona Enter para usar "main" por defecto): ');
  String? branch = stdin.readLineSync();
  if (branch == null || branch.trim().isEmpty) {
    branch = 'main';
  }

  print('\nIniciando proceso...\n');

  // Inicializar git si no lo está
  await runCommand('git', ['init']);

  // Agregar archivos
  print('Agregando archivos...');
  await runCommand('git', ['add', '.']);

  // Crear el commit
  print('Creando commit...');
  await runCommand('git', ['commit', '-m', commitMessage]);

  // Cambiar/establecer la rama
  print('Estableciendo rama: $branch');
  await runCommand('git', ['branch', '-M', branch]);

  // Agregar el origin si se proporcionó un link
  if (repoLink != null && repoLink.trim().isNotEmpty) {
    print('Configurando el repositorio remoto...');
    await runCommand('git', ['remote', 'remove', 'origin'], ignoreError: true);
    await runCommand('git', ['remote', 'add', 'origin', repoLink.trim()]);
  }

  // Hacer el push
  print('Subiendo cambios a GitHub...');
  var pushResult = await runCommand('git', ['push', '-u', 'origin', branch], ignoreError: true);
  
  if (pushResult == 0) {
    print('\n=============================================');
    print('  ¡REPOSITORIO ENVIADO CON ÉXITO!');
    print('=============================================');
  } else {
    print('\n=============================================');
    print('  HUBO UN ERROR AL ENVIAR A GITHUB.');
    print('  Verifica que el link sea correcto y que tengas los permisos necesarios.');
    print('=============================================');
  }
}

Future<int> runCommand(String executable, List<String> arguments, {bool ignoreError = false}) async {
  var result = await Process.run(executable, arguments);
  
  String out = result.stdout.toString().trim();
  String err = result.stderr.toString().trim();
  
  if (out.isNotEmpty) print(out);
  
  if (result.exitCode != 0 && !ignoreError) {
    print('Error ejecutando: $executable ${arguments.join(' ')}');
    if (err.isNotEmpty) print(err);
  }
  return result.exitCode;
}
