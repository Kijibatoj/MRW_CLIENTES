class EnvioExterno {
  final int envioId;
  final String nroEnvio;
  final String? numGuiaAlterno;
  final String fecha;
  final String? fechaEntrega;
  final String? nombreEmisor;
  final String? tlfEmisor;
  final String? emailEmisor;
  final String? tipoDniEmisor;
  final String? dniEmisor;
  final String? nombreRecep;
  final String? tlfRecep;
  final String? emailRecep;
  final String? tipoDniRecep;
  final String? dniRecep;
  final String? direccion;
  final String? agenciaRecepId;
  final String? descripcion;
  final int? enviosEstatusId;
  final EnvioEstatus? envioEstatus;

  EnvioExterno({
    required this.envioId,
    required this.nroEnvio,
    this.numGuiaAlterno,
    required this.fecha,
    this.fechaEntrega,
    this.nombreEmisor,
    this.tlfEmisor,
    this.emailEmisor,
    this.tipoDniEmisor,
    this.dniEmisor,
    this.nombreRecep,
    this.tlfRecep,
    this.emailRecep,
    this.tipoDniRecep,
    this.dniRecep,
    this.direccion,
    this.agenciaRecepId,
    this.descripcion,
    this.enviosEstatusId,
    this.envioEstatus,
  });

  factory EnvioExterno.fromJson(Map<String, dynamic> json) {
    return EnvioExterno(
      envioId: json['envio_id'] ?? 0,
      nroEnvio: json['nro_envio'] ?? '',
      numGuiaAlterno: json['num_guia_alterno'],
      fecha: json['fecha'] ?? '',
      fechaEntrega: json['fecha_entrega'],
      nombreEmisor: json['nombre_emisor'],
      tlfEmisor: json['tlf_emisor'],
      emailEmisor: json['email_emisor'],
      tipoDniEmisor: json['tipo_dni_emisor'],
      dniEmisor: json['dni_emisor'],
      nombreRecep: json['nombre_recep'],
      tlfRecep: json['tlf_recep'],
      emailRecep: json['email_recep'],
      tipoDniRecep: json['tipo_dni_recep'],
      dniRecep: json['dni_recep'],
      direccion: json['direccion'],
      agenciaRecepId: json['agencia_recep_id'],
      descripcion: json['descripcion'],
      enviosEstatusId: json['envios_estatus_id'],
      envioEstatus:
          json['envio_estatus'] != null
              ? EnvioEstatus.fromJson(json['envio_estatus'])
              : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'envio_id': envioId,
      'nro_envio': nroEnvio,
      'num_guia_alterno': numGuiaAlterno,
      'fecha': fecha,
      'fecha_entrega': fechaEntrega,
      'nombre_emisor': nombreEmisor,
      'tlf_emisor': tlfEmisor,
      'email_emisor': emailEmisor,
      'tipo_dni_emisor': tipoDniEmisor,
      'dni_emisor': dniEmisor,
      'nombre_recep': nombreRecep,
      'tlf_recep': tlfRecep,
      'email_recep': emailRecep,
      'tipo_dni_recep': tipoDniRecep,
      'dni_recep': dniRecep,
      'direccion': direccion,
      'agencia_recep_id': agenciaRecepId,
      'descripcion': descripcion,
      'envios_estatus_id': enviosEstatusId,
      'envio_estatus': envioEstatus?.toJson(),
    };
  }
}

class EnvioEstatus {
  final int enviosEstatusId;
  final String estatus;
  final String? createdAt;
  final String? updatedAt;

  EnvioEstatus({
    required this.enviosEstatusId,
    required this.estatus,
    this.createdAt,
    this.updatedAt,
  });

  factory EnvioEstatus.fromJson(Map<String, dynamic> json) {
    return EnvioEstatus(
      enviosEstatusId: json['envios_estatus_id'] ?? 0,
      estatus: json['estatus'] ?? '',
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'envios_estatus_id': enviosEstatusId,
      'estatus': estatus,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}

class EnviosResponse {
  final List<EnvioExterno> envios;

  EnviosResponse({required this.envios});

  factory EnviosResponse.fromJson(Map<String, dynamic> json) {
    return EnviosResponse(
      envios:
          (json['envios'] as List<dynamic>? ?? [])
              .map((envio) => EnvioExterno.fromJson(envio))
              .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'envios': envios.map((envio) => envio.toJson()).toList()};
  }
}
