// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get haveAccount => '¿Ya tienes una cuenta?';

  @override
  String get dashboard => 'Tablero';

  @override
  String get students => 'Estudiantes';

  @override
  String get classes => 'Clases';

  @override
  String get calendar => 'Calendario';

  @override
  String get availability => 'Disponibilidad';

  @override
  String get details => 'Detalles';

  @override
  String get more => 'Más';

  @override
  String get signOut => 'Cerrar sesión';

  @override
  String get areYouSure => '¿Estas seguro?';

  @override
  String get cancel => 'Cancelar';

  @override
  String get yes => 'si';

  @override
  String get noClass => 'No hay clases para ti en este momento.';

  @override
  String get noData => 'Datos no disponibles';

  @override
  String get signUpWithGoogle => 'Registrarse con Google';

  @override
  String get signUpWithSocialNetworks => 'Registrarse con redes sociales';

  @override
  String get createAnAccount => 'Crea una nueva cuenta';

  @override
  String get generalError =>
      'Había un problema. Registramos los detalles técnicos para una mayor investigación.';

  @override
  String get connectionError =>
      'No se puede conectar con el servidor. Comprueba tu conexión a internet e inténtalo de nuevo.';

  @override
  String get passwordComplexity =>
      'Las contraseñas deben tener al menos 8 caracteres y contener al menos 3 de los siguientes: mayúsculas (A-Z), minúsculas (a-z), números (0-9) y caracteres especiales (por ejemplo,!@#\$%^&*)';

  @override
  String get authFailed => 'Nombre de usuario o contraseña incorrectos.';

  @override
  String get notificationDismiss => 'Entendido';

  @override
  String get signUp => 'Registrarse';

  @override
  String get noAccount => '¿No tienes una cuenta?';

  @override
  String get loginWithGoogle => 'Iniciar sesión con Google';

  @override
  String get loginWithSocialNetworks => 'Iniciar sesión con redes sociales';

  @override
  String get forgotPassword => 'Olvidé mi contraseña';

  @override
  String get password => 'Contraseña';

  @override
  String get email => 'Correo electrónico';

  @override
  String get login => 'Iniciar sesión';

  @override
  String get studentNote => 'Notas para estudiantes';

  @override
  String get recordOfWork => 'Notas, registro de trabajo, ...';

  @override
  String get internalNote => 'Notas internas';

  @override
  String get level => 'Nivel';

  @override
  String get addOtherStudentsToAttendanceList =>
      '¿Quieres agregar otros estudiantes a la lista de asistencia?';

  @override
  String get cancelled => 'Cancelado';

  @override
  String get requested => 'Solicitado';

  @override
  String get missedAttendances => 'Asistencias pendientes';

  @override
  String get missedAttendancesEmptyList =>
      '¡Buen trabajo! Todos ustedes han hecho con la asistencia a clase.';

  @override
  String get listOfTodaysClasses => 'Lista de las clases de hoy';

  @override
  String get tempRegistrationPath =>
      'Considere primero crear una cuenta en Demiks Admin.';

  @override
  String get duplicateEmail =>
      'Ya existe otro elemento con el mismo correo electrónico.';

  @override
  String get breakTimeMinutesBreak => 'value minutos de descanso';

  @override
  String get verificationCode => 'Código de verificación';

  @override
  String get verificationCodeDescription =>
      'Compruebe su correo electrónico e introduzca el código aquí';

  @override
  String get verificationDoesNotMatch =>
      'Este código no coincide. Por favor, inténtelo de nuevo.';

  @override
  String get continueCapital => 'Continuar';

  @override
  String get beforeEmailValidation =>
      'Introduzca su correo electrónico para crear una cuenta.';

  @override
  String get verificationCodeExpired =>
      'Su código de verificación ha caducado. Por favor, inicie el proceso de nuevo.';

  @override
  String get validationError =>
      'Los datos proporcionados para esta operación no son válidos o están incompletos.';

  @override
  String get chapters => 'Capítulos';

  @override
  String get bookNameAttendanceHint =>
      '¿En qué capítulo de bookName has trabajado hoy?';

  @override
  String get noUserFound =>
      'No se ha encontrado ningún usuario con este correo electrónico. Por favor, regístrese primero.';

  @override
  String get absenceInMinutes => 'Ausencia en minutos';

  @override
  String get required => 'Obligatorio';

  @override
  String get invalid => 'Inválido';

  @override
  String get save => 'Ahorrar';

  @override
  String get studentProgressArea => 'Área de Progreso del Estudiante';

  @override
  String get studentProgressAreas => 'Áreas de Progreso del Estudiante';

  @override
  String get topics => 'Temas';

  @override
  String get chapter => 'Capítulo';

  @override
  String get switchAccount => 'Cambiar cuentas';

  @override
  String get joinSchool => 'Únete a la Escuela';

  @override
  String get pickOption => 'Elija una opción';

  @override
  String get joinMyInlingua => 'Unirse en my.inlingua';

  @override
  String get myInlinguaUnavailable =>
      'No se pudo abrir my.inlingua. Inténtelo de nuevo en un momento.';

  @override
  String get absenceReason => 'Motivo';

  @override
  String get absenceReasonExcused => 'Justificada';

  @override
  String get absenceReasonUnexcused => 'Injustificada';

  @override
  String get absenceReasonParagraph14 => 'Ausente según § 14 (4) IntV';

  @override
  String get studentSignatures => 'Firmas de los estudiantes';

  @override
  String get handDeviceToStudents =>
      'La asistencia se ha guardado. Entrega el dispositivo a tus estudiantes para que cada uno firme la lista de asistencia.';

  @override
  String get startSigning => 'Empezar';

  @override
  String get skipSignatures => 'Omitir';

  @override
  String get selectYourName => 'Selecciona tu nombre en la lista.';

  @override
  String get returnDeviceToTeacher =>
      'Todos han firmado. Devuelve el dispositivo a tu profesor.';

  @override
  String get signHere => 'Firma en el recuadro de abajo.';

  @override
  String get clearSignature => 'Borrar';

  @override
  String get signed => 'Firmado';

  @override
  String get done => 'Listo';

  @override
  String get finishSigning => 'Terminar (profesor)';

  @override
  String get homework => 'Tarea';

  @override
  String get homeworkStepHint =>
      '¿Hay algo que la clase deba hacer para la próxima vez? Se añade a la pestaña Tareas de la clase y vence en la próxima sesión, salvo que lo cambies. Déjalo vacío u omite este paso si no hay ninguna.';

  @override
  String get homeworkDescription => '¿Qué debe hacer la clase?';

  @override
  String get homeworkDueIn => 'Vence en';

  @override
  String get homeworkSessions => 'Sesiones';

  @override
  String get homeworkDays => 'Días';

  @override
  String get homeworkNumberOfSessions => 'Número de sesiones';

  @override
  String get homeworkNumberOfDays => 'Número de días';

  @override
  String get homeworkGraded => 'Calificar esta tarea';

  @override
  String get homeworkMaxGrade => 'Nota máxima';

  @override
  String get skip => 'Omitir';

  @override
  String get joinsHybridClassOnline => 'Asiste en línea a esta clase híbrida.';
}
