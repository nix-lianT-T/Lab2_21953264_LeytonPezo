:-encoding(utf8).
:- module('plataforma_21953264_LeytonPezo',
    [
    plataforma/5,
    vincularAgentes/4,
    encolarTarea/3,
    buscarTarea/3,
    agentesPorRol/3,
    planificarTarea/4,
    is_plataforma/1,
    get_agentes_plataforma/2,
    get_cola_plataforma/2,
    get_ciclo_plataforma/2,
    get_maxciclos_plataforma/2,
    get_seed_plataforma/2,
    get_historial_plataforma/2,
    set_agentes_plataforma/3,
    set_cola_plataforma/3,
    set_ciclo_plataforma/3,
    set_historial_plataforma/3,
    agregarHistorial/3
    ]).
:- use_module('Codigo-Base_21953264_LeytonPezo').
:- use_module('herramienta_21953264_LeytonPezo').
:- use_module('agente_21953264_LeytonPezo').
:- use_module('tarea_21953264_LeytonPezo').


/*TDA Plataforma*/
/*
Agentes(lista de agente) -> agentes
Cola(lista de tarea) -> tareas ordenadas por prioridad
Ciclo(int >= 0) -> ciclo actual, parte en 0
MaxCiclos(int > 0) -> maximo de ciclos
Seed(int > 0) -> semilla del generador de calidad
Historial(lista de string) -> eventos, del mas antiguo al mas reciente
*/


/* Constructor Plataforma */

%Cabecera: plataforma(Agentes, Tareas, MaxCiclos, Seed, Plataforma)/5
%Descripcion: base para crear un TDA plataforma
%Dom: Agentes (lista de agente) X Tareas (lista de tarea) X MaxCiclos (int) X Seed (int)
%Rec: Plataforma
%Estrategia: no aplica
plataforma(Agentes, Tareas, MaxCiclos, Seed,
           [Agentes, Cola, 0, MaxCiclos, Seed, []]) :-
    encolarTodas([], Tareas, Cola).

/* Auxiliares del constructor */

%Cabecera: encolarTodas(ColaAcum, Tareas, Cola)/3
%Descripcion: encola las tareas una a una, en el orden de la lista
%Dom: ColaAcum (lista de tarea) X Tareas (lista de tarea)
%Rec: Cola (lista de tarea)
%Estrategia: recursion de cola
encolarTodas(Cola, [], Cola).
encolarTodas(ColaAcum, [Tarea | Resto], Cola) :-
    insertarEnCola(ColaAcum, Tarea, ColaNueva),
    encolarTodas(ColaNueva, Resto, Cola).

%Cabecera: insertarEnCola(Cola, Tarea, ColaNueva)/3
%Descripcion: pone la tarea en la cola, segun su prioridad
%Dom: Cola (lista de tarea) X Tarea (tarea)
%Rec: ColaNueva (lista de tarea)
%Estrategia: recursion natural
insertarEnCola([], Tarea, [Tarea]).
insertarEnCola([Primera | Resto], Tarea, ColaNueva) :-
    get_prioridad_tarea(Primera, PrioPrimera),
    get_prioridad_tarea(Tarea, PrioTarea),
    ( PrioPrimera =< PrioTarea
    -> ColaNueva = [Primera | Cola2], % la primera va antes
       insertarEnCola(Resto, Tarea, Cola2)
    ;  ColaNueva = [Tarea, Primera | Resto] % aqui queda la tarea
    ).


/* Pertenencia */

%Cabecera: is_plataforma(Termino)/1
%Descripcion: verifica que el termino tiene la forma de una plataforma
%Dom: Termino (termino)
%Rec: booleano
%Estrategia: no aplica
is_plataforma([Agentes, Cola, Ciclo, MaxCiclos, Seed, Historial]) :-
    is_list(Agentes),
    forall(member(A, Agentes), is_agente(A)),
    is_list(Cola),
    forall(member(T, Cola), is_tarea(T)),
    integer(Ciclo), Ciclo >= 0,
    integer(MaxCiclos), MaxCiclos > 0,
    integer(Seed), Seed > 0,
    is_list(Historial),
    forall(member(E, Historial), string(E)).


/* Selectores */

%Cabecera: get_agentes_plataforma(Plataforma, Agentes)/2
%Descripcion: obtiene los agentes de una plataforma
%Dom: Plataforma (plataforma)
%Rec: Agentes (lista de agente)
%Estrategia: no aplica
get_agentes_plataforma([Agentes, _, _, _, _, _], Agentes).

%Cabecera: get_cola_plataforma(Plataforma, Cola)/2
%Descripcion: obtiene la cola de tareas de una plataforma
%Dom: Plataforma (plataforma)
%Rec: Cola (lista de tarea)
%Estrategia: no aplica
get_cola_plataforma([_, Cola, _, _, _, _], Cola).

%Cabecera: get_ciclo_plataforma(Plataforma, Ciclo)/2
%Descripcion: obtiene el ciclo actual de una plataforma
%Dom: Plataforma (plataforma)
%Rec: Ciclo (int)
%Estrategia: no aplica
get_ciclo_plataforma([_, _, Ciclo, _, _, _], Ciclo).

%Cabecera: get_maxciclos_plataforma(Plataforma, MaxCiclos)/2
%Descripcion: obtiene el maximo de ciclos de una plataforma
%Dom: Plataforma (plataforma)
%Rec: MaxCiclos (int)
%Estrategia: no aplica
get_maxciclos_plataforma([_, _, _, MaxCiclos, _, _], MaxCiclos).

%Cabecera: get_seed_plataforma(Plataforma, Seed)/2
%Descripcion: obtiene la semilla de una plataforma
%Dom: Plataforma (plataforma)
%Rec: Seed (int)
%Estrategia: no aplica
get_seed_plataforma([_, _, _, _, Seed, _], Seed).

%Cabecera: get_historial_plataforma(Plataforma, Historial)/2
%Descripcion: obtiene el historial de una plataforma
%Dom: Plataforma (plataforma)
%Rec: Historial (lista de string)
%Estrategia: no aplica
get_historial_plataforma([_, _, _, _, _, Historial], Historial).


/* Modificadores */

%Cabecera: set_agentes_plataforma(Plataforma, NuevosAgentes, PlataformaNueva)/3
%Descripcion: cambia la lista de agentes de una plataforma
%Dom: Plataforma (plataforma) X NuevosAgentes (lista de agente)
%Rec: PlataformaNueva (plataforma)
%Estrategia: no aplica
set_agentes_plataforma([_, C, Ci, M, S, H], NuevosAgentes,
                       [NuevosAgentes, C, Ci, M, S, H]).

%Cabecera: set_cola_plataforma(Plataforma, NuevaCola, PlataformaNueva)/3
%Descripcion: cambia la cola de tareas de una plataforma
%Dom: Plataforma (plataforma) X NuevaCola (lista de tarea)
%Rec: PlataformaNueva (plataforma)
%Estrategia: no aplica
set_cola_plataforma([A, _, Ci, M, S, H], NuevaCola,
                    [A, NuevaCola, Ci, M, S, H]).

%Cabecera: set_ciclo_plataforma(Plataforma, NuevoCiclo, PlataformaNueva)/3
%Descripcion: cambia el ciclo actual de una plataforma
%Dom: Plataforma (plataforma) X NuevoCiclo (int)
%Rec: PlataformaNueva (plataforma)
%Estrategia: no aplica
set_ciclo_plataforma([A, C, _, M, S, H], NuevoCiclo,
                     [A, C, NuevoCiclo, M, S, H]).

%Cabecera: set_historial_plataforma(Plataforma, NuevoHistorial, PlataformaNueva)/3
%Descripcion: cambia el historial de una plataforma
%Dom: Plataforma (plataforma) X NuevoHistorial (lista de string)
%Rec: PlataformaNueva (plataforma)
%Estrategia: no aplica
set_historial_plataforma([A, C, Ci, M, S, _], NuevoHistorial,
                         [A, C, Ci, M, S, NuevoHistorial]).


/* Auxiliar del historial */

%Cabecera: agregarHistorial(Plataforma, Evento, PlataformaNueva)/3
%Descripcion: agrega un evento al final del historial
%Dom: Plataforma (plataforma) X Evento (string)
%Rec: PlataformaNueva (plataforma)
%Estrategia: no aplica
agregarHistorial(Plataforma, Evento, PlataformaNueva) :-
    get_historial_plataforma(Plataforma, Historial),
    append(Historial, [Evento], NuevoHistorial),
    set_historial_plataforma(Plataforma, NuevoHistorial, PlataformaNueva).






















/* RF06 vincularAgentes */

/* Funciones auxiliares */

%Cabecera: buscarAgente(Agentes, Id, Agente)/3
%Descripcion: busca un agente por su id
%Dom: Agentes (lista de agente) X Id (int)
%Rec: Agente (agente)
%Estrategia: recursion natural
buscarAgente([Agente | Resto], Id, Encontrado) :-
    get_id_agente(Agente, IdAgente),
    ( IdAgente =:= Id
    -> Encontrado = Agente
    ;  buscarAgente(Resto, Id, Encontrado)
    ).

%Cabecera: vinculoValido(Supervisor, Subordinado)/2
%Descripcion: verifica que el supervisor pueda supervisar al subordinado
%Dom: Supervisor (agente) X Subordinado (agente)
%Rec: booleano
%Estrategia: no aplica
vinculoValido(Supervisor, Subordinado) :-
    get_rol_agente(Supervisor, orquestador),
    \+ get_rol_agente(Subordinado, orquestador),
    get_supervisor_agente(Subordinado, []).

%Cabecera: agregarSubordinado(Supervisor, IdSubordinado, NuevoSupervisor)/3
%Descripcion: agrega el id del subordinado al final de la lista de subordinados
%Dom: Supervisor (agente) X IdSubordinado (int)
%Rec: NuevoSupervisor (agente)
%Estrategia: no aplica
agregarSubordinado(Supervisor, IdSubordinado, NuevoSupervisor) :-
    get_subordinados_agente(Supervisor, Subordinados),
    append(Subordinados, [IdSubordinado], NuevosSubordinados),
    set_subordinados_agente(Supervisor, NuevosSubordinados, NuevoSupervisor).

%Cabecera: reemplazarAgente(Agentes, Nuevo, AgentesNuevos)/3
%Descripcion: cambia el agente que tiene el mismo id que Nuevo
%Dom: Agentes (lista de agente) X Nuevo (agente)
%Rec: AgentesNuevos (lista de agente)
%Estrategia: recursion natural
reemplazarAgente([], _, []).
reemplazarAgente([Agente | Resto], Nuevo, [Salida | RestoNuevo]) :-
    get_id_agente(Agente, Id),
    get_id_agente(Nuevo, IdNuevo),
    ( Id =:= IdNuevo -> Salida = Nuevo ; Salida = Agente ),
    reemplazarAgente(Resto, Nuevo, RestoNuevo).

%Cabecera: armarEvento(Plataforma, Supervisor, Subordinado, Evento)/4
%Descripcion: arma el evento "ciclo N: A supervisa a B"
%Dom: Plataforma (plataforma) X Supervisor (agente) X Subordinado (agente)
%Rec: Evento (string)
%Estrategia: no aplica
armarEvento(Plataforma, Supervisor, Subordinado, Evento) :-
    get_ciclo_plataforma(Plataforma, Ciclo),
    get_nombre_agente(Supervisor, NombreSup),
    get_nombre_agente(Subordinado, NombreSub),
    format(string(Evento), "ciclo ~w: ~w supervisa a ~w", [Ciclo, NombreSup, NombreSub]).

%Cabecera: vincularAgentes(Plataforma, IdSupervisor, IdSubordinado, PlataformaSalida)/4
%Descripcion: el supervisor pasa a supervisar al subordinado
%Dom: Plataforma (plataforma) X IdSupervisor (int) X IdSubordinado (int)
%Rec: PlataformaSalida (plataforma)
%Estrategia: no aplica
vincularAgentes(Plataforma, IdSupervisor, IdSubordinado, PlataformaSalida) :-
    get_agentes_plataforma(Plataforma, Agentes),
    buscarAgente(Agentes, IdSupervisor, Supervisor), % si no existe, falla
    buscarAgente(Agentes, IdSubordinado, Subordinado),
    vinculoValido(Supervisor, Subordinado),
    agregarSubordinado(Supervisor, IdSubordinado, NuevoSupervisor),
    set_supervisor_agente(Subordinado, IdSupervisor, NuevoSubordinado),
    reemplazarAgente(Agentes, NuevoSupervisor, Agentes1),
    reemplazarAgente(Agentes1, NuevoSubordinado, Agentes2),
    set_agentes_plataforma(Plataforma, Agentes2, Plataforma1),
    armarEvento(Plataforma, Supervisor, Subordinado, Evento),
    agregarHistorial(Plataforma1, Evento, PlataformaSalida).









/* RF07 encolarTarea */

/* Funciones auxiliares */

%Cabecera: buscarEnCola(Cola, IdTarea, Tarea)/3
%Descripcion: busca una tarea por su id en una lista de tareas
%Dom: Cola (lista de tarea) X IdTarea (int)
%Rec: Tarea (tarea)
%Estrategia: recursion natural
buscarEnCola([Tarea | Resto], IdTarea, Encontrada) :-
    get_id_tarea(Tarea, Id),
    ( Id =:= IdTarea
    -> Encontrada = Tarea
    ;  buscarEnCola(Resto, IdTarea, Encontrada)
    ).

%Cabecera: buscarTarea(Plataforma, IdTarea, Tarea)/3
%Descripcion: busca una tarea por su id en la cola de la plataforma
%Dom: Plataforma (plataforma) X IdTarea (int)
%Rec: Tarea (tarea)
%Estrategia: no aplica
buscarTarea(Plataforma, IdTarea, Tarea) :-
    get_cola_plataforma(Plataforma, Cola),
    buscarEnCola(Cola, IdTarea, Tarea).

%Cabecera: noExisteId(Cola, Id)/2
%Descripcion: verifica que ninguna tarea de la cola tenga ese id
%Dom: Cola (lista de tarea) X Id (int)
%Rec: booleano
%Estrategia: recursion natural
noExisteId([], _).
noExisteId([Tarea | Resto], Id) :-
    get_id_tarea(Tarea, IdTarea),
    IdTarea =\= Id,
    noExisteId(Resto, Id).

%Cabecera: encolarTarea(Plataforma, Tarea, PlataformaSalida)/3
%Descripcion: inserta la tarea en la cola, segun su prioridad
%Dom: Plataforma (plataforma) X Tarea (tarea)
%Rec: PlataformaSalida (plataforma)
%Estrategia: no aplica
encolarTarea(Plataforma, Tarea, PlataformaSalida) :-
    get_id_tarea(Tarea, Id),
    get_cola_plataforma(Plataforma, Cola),
    noExisteId(Cola, Id), % si el id ya existe, falla
    insertarEnCola(Cola, Tarea, ColaNueva),
    set_cola_plataforma(Plataforma, ColaNueva, PlataformaSalida).







/* RF08 agentesPorRol */

/* Funciones auxiliares */

%Cabecera: delRol(Rol, Agente)/2
%Descripcion: verifica que el agente tenga ese rol
%Dom: Rol (atomo de roles) X Agente (agente)
%Rec: booleano
%Estrategia: no aplica
delRol(Rol, Agente) :-
    get_rol_agente(Agente, Rol).

%Cabecera: esGenerico(Agente)/1
%Descripcion: verifica que el agente sea generico
%Dom: Agente (agente)
%Rec: booleano
%Estrategia: no aplica
esGenerico(Agente) :-
    get_rol_agente(Agente, generico).

%Cabecera: agentesPorRol(Plataforma, Rol, Agentes)/3
%Descripcion: entrega los agentes disponibles del rol y despues los genericos disponibles
%Dom: Plataforma (plataforma) X Rol (atomo de roles)
%Rec: Agentes (lista de agente)
%Estrategia: orden superior
agentesPorRol(Plataforma, Rol, Agentes) :-
    get_agentes_plataforma(Plataforma, TodosLosAgentes),
    include(agenteDisponible, TodosLosAgentes, Disponibles),
    include(delRol(Rol), Disponibles, DelRol),
    include(esGenerico, Disponibles, Genericos),
    ( Rol == generico
    -> Agentes = Genericos % asi no se repiten
    ;  append(DelRol, Genericos, Agentes)
    ).







/* RF09 planificarTarea */

/* Funciones auxiliares */

%Cabecera: crearSubtareas(Tarea, N, I, Restante, Subtareas)/5
%Descripcion: crea las N subtareas de una tarea, repartiendo la complejidad
%Dom: Tarea (tarea) X N (int) X I (int) X Restante (int)
%Rec: Subtareas (lista de tarea)
%Estrategia: recursion natural
crearSubtareas(Tarea, N, I, Restante, Subtareas) :-
    ( I > N
    -> Subtareas = [] % ya estan todas
    ;  Faltan is N - I + 1,
       ComplejidadI is (Restante + Faltan - 1) // Faltan, % redondea hacia arriba
       get_id_tarea(Tarea, Id),
       IdSub is Id * 10 + I,
       get_descripcion_tarea(Tarea, Descripcion),
       format(string(DescSub), "~w (parte ~w de ~w)", [Descripcion, I, N]),
       get_rol_tarea(Tarea, Rol),
       get_herramienta_tarea(Tarea, Herramienta),
       get_datos_tarea(Tarea, Datos),
       get_prioridad_tarea(Tarea, Prioridad),
       tarea(IdSub, DescSub, Rol, Herramienta, Datos, ComplejidadI, Prioridad, Sub),
       Restante2 is Restante - ComplejidadI,
       I2 is I + 1,
       Subtareas = [Sub | Resto],
       crearSubtareas(Tarea, N, I2, Restante2, Resto)
    ).

%Cabecera: ningunaExiste(Cola, Subtareas)/2
%Descripcion: verifica que ninguna subtarea tenga un id que ya esta en la cola
%Dom: Cola (lista de tarea) X Subtareas (lista de tarea)
%Rec: booleano
%Estrategia: recursion natural
ningunaExiste(_, []).
ningunaExiste(Cola, [Sub | Resto]) :-
    get_id_tarea(Sub, Id),
    noExisteId(Cola, Id),
    ningunaExiste(Cola, Resto).

%Cabecera: encolarSubtareas(Plataforma, Subtareas, PlataformaSalida)/3
%Descripcion: encola las subtareas una a una, en orden
%Dom: Plataforma (plataforma) X Subtareas (lista de tarea)
%Rec: PlataformaSalida (plataforma)
%Estrategia: recursion de cola
encolarSubtareas(Plataforma, [], Plataforma).
encolarSubtareas(Plataforma, [Sub | Resto], PlataformaSalida) :-
    encolarTarea(Plataforma, Sub, Plataforma1),
    encolarSubtareas(Plataforma1, Resto, PlataformaSalida).

%Cabecera: planificarTarea(Plataforma, IdTarea, Partes, PlataformaSalida)/4
%Descripcion: parte una tarea pendiente en subtareas y las encola
%Dom: Plataforma (plataforma) X IdTarea (int) X Partes (int)
%Rec: PlataformaSalida (plataforma)
%Estrategia: no aplica
planificarTarea(Plataforma, IdTarea, Partes, PlataformaSalida) :-
    buscarTarea(Plataforma, IdTarea, Tarea), % si no existe, falla
    get_estado_tarea(Tarea, pendiente),
    Partes >= 2,
    get_complejidad_tarea(Tarea, Complejidad),
    Complejidad >= Partes,
    crearSubtareas(Tarea, Partes, 1, Complejidad, Subtareas),
    get_cola_plataforma(Plataforma, Cola),
    ningunaExiste(Cola, Subtareas), % si algun id ya existe, falla
    quitarTarea(Cola, IdTarea, ColaSin),
    set_cola_plataforma(Plataforma, ColaSin, Plataforma1),
    encolarSubtareas(Plataforma1, Subtareas, Plataforma2),
    get_ciclo_plataforma(Plataforma, Ciclo),
    format(string(Evento), "ciclo ~w: tarea ~w planificada en ~w subtareas", [Ciclo, IdTarea, Partes]),
    agregarHistorial(Plataforma2, Evento, PlataformaSalida).














/* RF10 asignarTarea */

/* Funciones auxiliares */

%Cabecera: dependenciaCumplida(Plataforma, Tarea)/2
%Descripcion: verifica que la tarea no dependa de otra, o que la otra este completada
%Dom: Plataforma (plataforma) X Tarea (tarea)
%Rec: booleano
%Estrategia: no aplica
dependenciaCumplida(Plataforma, Tarea) :-
    get_datos_tarea(Tarea, Datos),
    ( Datos = resultado(IdDependencia)
    -> buscarTarea(Plataforma, IdDependencia, Otra), % si no existe, falla
       get_estado_tarea(Otra, completada)
    ;  true
    ).

%Cabecera: tieneHerramienta(Nombre, Agente)/2
%Descripcion: verifica que el agente tenga una herramienta con ese nombre
%Dom: Nombre (string) X Agente (agente)
%Rec: booleano
%Estrategia: backtracking
tieneHerramienta(Nombre, Agente) :-
    get_herramientas_agente(Agente, Herramientas),
    string_lower(Nombre, NombreMin), % string_lower = "texto en minuscula"
    member(Herramienta, Herramientas),
    get_nombre_herramienta(Herramienta, NombreH),
    string_lower(NombreH, NombreHMin),
    NombreHMin == NombreMin,
    !. % basta con una

%Cabecera: herramientaUtilizable(Tarea, Agente)/2
%Descripcion: verifica que el agente tenga una herramienta utilizable para la tarea
%Dom: Tarea (tarea) X Agente (agente)
%Rec: booleano
%Estrategia: no aplica
herramientaUtilizable(Tarea, Agente) :-
    get_rol_agente(Agente, RolAgente),
    ( RolAgente == generico
    -> get_herramientas_agente(Agente, Herramientas),
       Herramientas \== []
    ;  get_rol_tarea(Tarea, RolTarea),
       RolAgente == RolTarea,
       get_herramienta_tarea(Tarea, Nombre),
       tieneHerramienta(Nombre, Agente)
    ).

%Cabecera: mejorAgente(Agente, Actual, Mejor)/3
%Descripcion: entrega el de mas tokens, y a igual cantidad el de menor id
%Dom: Agente (agente) X Actual (agente)
%Rec: Mejor (agente)
%Estrategia: no aplica
mejorAgente(Agente, Actual, Mejor) :-
    get_tokens_agente(Agente, Tokens1),
    get_tokens_agente(Actual, Tokens2),
    get_id_agente(Agente, Id1),
    get_id_agente(Actual, Id2),
    ( ( Tokens1 > Tokens2 ; Tokens1 =:= Tokens2, Id1 < Id2 )
    -> Mejor = Agente
    ;  Mejor = Actual
    ).

%Cabecera: elegirAgente(Plataforma, Tarea, Agente)/3
%Descripcion: elige el agente que toma la tarea
%Dom: Plataforma (plataforma) X Tarea (tarea)
%Rec: Agente (agente)
%Estrategia: orden superior
elegirAgente(Plataforma, Tarea, Agente) :-
    get_rol_tarea(Tarea, Rol),
    agentesPorRol(Plataforma, Rol, Candidatos),
    include(herramientaUtilizable(Tarea), Candidatos, Utiles), % include = "incluir": deja los que cumplen
    include(delRol(Rol), Utiles, RolExacto),
    ( RolExacto == [] -> Grupo = Utiles ; Grupo = RolExacto ),
    Grupo = [Primero | Resto], % si no hay nadie, falla
    foldl(mejorAgente, Resto, Primero, Agente). % foldl = "plegar": va quedandose con el mejor

%Cabecera: asignarTarea(Plataforma, IdTarea, PlataformaSalida)/3
%Descripcion: asigna una tarea pendiente al agente que la plataforma elige
%Dom: Plataforma (plataforma) X IdTarea (int)
%Rec: PlataformaSalida (plataforma)
%Estrategia: no aplica
asignarTarea(Plataforma, IdTarea, PlataformaSalida) :-
    buscarTarea(Plataforma, IdTarea, Tarea), % si no existe, falla
    get_estado_tarea(Tarea, pendiente),
    dependenciaCumplida(Plataforma, Tarea),
    elegirAgente(Plataforma, Tarea, Agente),
    get_id_agente(Agente, IdAgente),
    set_estado_tarea(Tarea, asignada, Tarea1),
    set_agente_tarea(Tarea1, IdAgente, TareaNueva),
    set_estado_agente(Agente, ocupado, AgenteNuevo),
    get_cola_plataforma(Plataforma, Cola),
    reemplazarTarea(Cola, TareaNueva, ColaNueva),
    get_agentes_plataforma(Plataforma, Agentes),
    reemplazarAgente(Agentes, AgenteNuevo, AgentesNuevos),
    set_cola_plataforma(Plataforma, ColaNueva, Plataforma1),
    set_agentes_plataforma(Plataforma1, AgentesNuevos, Plataforma2),
    get_ciclo_plataforma(Plataforma, Ciclo),
    get_nombre_agente(Agente, NombreAgente),
    format(string(Evento), "ciclo ~w: tarea ~w asignada a ~w", [Ciclo, IdTarea, NombreAgente]),
    agregarHistorial(Plataforma2, Evento, PlataformaSalida).





















/* RF11 ejecutarTarea */

/* Funciones auxiliares */

%Cabecera: verificarNombreHerramienta(Nombre, Herramienta)/2
%Descripcion: verifica que la herramienta tenga ese nombre, sin distinguir mayusculas
%Dom: Nombre (string) X Herramienta (herramienta)
%Rec: booleano
%Estrategia: no aplica
verificarNombreHerramienta(Nombre, Herramienta) :-
    get_nombre_herramienta(Herramienta, NombreHerramienta),
    string_lower(NombreHerramienta, Minuscula),
    string_lower(Nombre, Minuscula).

%Cabecera: elegirHerramienta(Agente, Tarea, Herramienta)/3
%Descripcion: elige la herramienta que el agente usa para la tarea
%Dom: Agente (agente) X Tarea (tarea)
%Rec: Herramienta (herramienta)
%Estrategia: orden superior
elegirHerramienta(Agente, _, Herramienta) :-
    get_rol_agente(Agente, generico),
    get_herramientas_agente(Agente, [Herramienta | _]). % el generico usa la primera
elegirHerramienta(Agente, Tarea, Herramienta) :-
    get_rol_agente(Agente, Rol),
    Rol \== generico,
    get_herramientas_agente(Agente, Herramientas),
    get_herramienta_tarea(Tarea, Nombre),
    include(verificarNombreHerramienta(Nombre), Herramientas, [Herramienta | _]).

%Cabecera: obtenerDatosEntrada(Plataforma, Tarea, Datos)/3
%Descripcion: entrega los datos de la tarea, o el resultado de la tarea de la que depende
%Dom: Plataforma (plataforma) X Tarea (tarea)
%Rec: Datos (termino)
%Estrategia: no aplica
obtenerDatosEntrada(Plataforma, Tarea, Datos) :-
    get_datos_tarea(Tarea, resultado(IdDependencia)),
    buscarTarea(Plataforma, IdDependencia, TareaDependencia),
    get_resultado_tarea(TareaDependencia, Datos).
obtenerDatosEntrada(_, Tarea, Datos) :-
    get_datos_tarea(Tarea, Datos),
    Datos \= resultado(_).

%Cabecera: calcularCostoEjecucion(Agente, Tarea, Herramienta, Costo)/4
%Descripcion: costo de la herramienta mas complejidad mas largo de la memoria
%Dom: Agente (agente) X Tarea (tarea) X Herramienta (herramienta)
%Rec: Costo (int)
%Estrategia: no aplica
calcularCostoEjecucion(Agente, Tarea, Herramienta, Costo) :-
    get_costo_herramienta(Herramienta, CostoHerramienta),
    get_complejidad_tarea(Tarea, Complejidad),
    get_memoria_agente(Agente, Memoria),
    length(Memoria, LargoMemoria),
    Costo is CostoHerramienta + Complejidad + LargoMemoria.

%Cabecera: recortarMemoria(Memoria, N, MemoriaRecortada)/3
%Descripcion: deja solo los primeros N ids de la memoria
%Dom: Memoria (lista de int) X N (int)
%Rec: MemoriaRecortada (lista de int)
%Estrategia: recursion natural
recortarMemoria([], _, []).
recortarMemoria([_ | _], 0, []).
recortarMemoria([Id | Resto], N, [Id | RestoRecortado]) :-
    N > 0,
    N2 is N - 1,
    recortarMemoria(Resto, N2, RestoRecortado).

%Cabecera: calcularEstadoSegunTokens(Tokens, Estado)/2
%Descripcion: agotado si no quedan tokens, disponible si quedan
%Dom: Tokens (int)
%Rec: Estado (atomo)
%Estrategia: no aplica
calcularEstadoSegunTokens(0, agotado).
calcularEstadoSegunTokens(Tokens, disponible) :-
    Tokens > 0.

%Cabecera: gastarTokens(Agente, Costo, AgenteNuevo)/3
%Descripcion: el agente gasta el costo y queda disponible o agotado
%Dom: Agente (agente) X Costo (int)
%Rec: AgenteNuevo (agente)
%Estrategia: no aplica
gastarTokens(Agente, Costo, AgenteNuevo) :-
    get_tokens_agente(Agente, Tokens),
    TokensNuevos is Tokens - Costo,
    set_tokens_agente(Agente, TokensNuevos, Agente1),
    calcularEstadoSegunTokens(TokensNuevos, Estado),
    set_estado_agente(Agente1, Estado, AgenteNuevo).

%Cabecera: calcularNivelCalidad(Plataforma, IdTarea, Intento, Nivel)/4
%Descripcion: dice si la calidad es baja o buena con el ciclo actual
%Dom: Plataforma (plataforma) X IdTarea (int) X Intento (int)
%Rec: Nivel (atomo)
%Estrategia: no aplica
calcularNivelCalidad(Plataforma, IdTarea, Intento, baja) :-
    get_seed_plataforma(Plataforma, Seed),
    get_ciclo_plataforma(Plataforma, Ciclo),
    calidad(Seed, IdTarea, Ciclo, Intento, Calidad),
    umbralCalidad(Umbral),
    Calidad < Umbral.
calcularNivelCalidad(Plataforma, IdTarea, Intento, buena) :-
    get_seed_plataforma(Plataforma, Seed),
    get_ciclo_plataforma(Plataforma, Ciclo),
    calidad(Seed, IdTarea, Ciclo, Intento, Calidad),
    umbralCalidad(Umbral),
    Calidad >= Umbral.

%Cabecera: actualizarPlataforma(Plataforma, Tarea, Agente, Texto, PlataformaSalida)/5
%Descripcion: guarda la tarea y el agente nuevos y agrega el evento "ciclo N: Texto"
%Dom: Plataforma (plataforma) X Tarea (tarea) X Agente (agente) X Texto (string)
%Rec: PlataformaSalida (plataforma)
%Estrategia: no aplica
actualizarPlataforma(Plataforma, Tarea, Agente, Texto, PlataformaSalida) :-
    get_cola_plataforma(Plataforma, Cola),
    reemplazarTarea(Cola, Tarea, ColaNueva),
    get_agentes_plataforma(Plataforma, Agentes),
    reemplazarAgente(Agentes, Agente, AgentesNuevos),
    set_cola_plataforma(Plataforma, ColaNueva, Plataforma1),
    set_agentes_plataforma(Plataforma1, AgentesNuevos, Plataforma2),
    get_ciclo_plataforma(Plataforma, Ciclo),
    format(string(Evento), "ciclo ~w: ~w", [Ciclo, Texto]),
    agregarHistorial(Plataforma2, Evento, PlataformaSalida).

%Cabecera: marcarTareaFallida(Plataforma, Tarea, Agente, Resultado, Texto, PlataformaSalida)/6
%Descripcion: deja la tarea fallida con ese resultado y registra el evento
%Dom: Plataforma (plataforma) X Tarea (tarea) X Agente (agente) X Resultado (string) X Texto (string)
%Rec: PlataformaSalida (plataforma)
%Estrategia: no aplica
marcarTareaFallida(Plataforma, Tarea, Agente, Resultado, Texto, PlataformaSalida) :-
    set_estado_tarea(Tarea, fallida, Tarea1),
    set_resultado_tarea(Tarea1, Resultado, TareaNueva),
    actualizarPlataforma(Plataforma, TareaNueva, Agente, Texto, PlataformaSalida).

%Cabecera: marcarTareaCompletada(Plataforma, Tarea, Agente, Herramienta, Formato, PlataformaSalida)/6
%Descripcion: completa la tarea, la guarda en la memoria del agente y registra el evento
%Dom: Plataforma (plataforma) X Tarea (tarea) X Agente (agente) X Herramienta (herramienta) X Formato (string)
%Rec: PlataformaSalida (plataforma)
%Estrategia: no aplica
marcarTareaCompletada(Plataforma, Tarea, Agente, Herramienta, Formato, PlataformaSalida) :-
    obtenerDatosEntrada(Plataforma, Tarea, Datos),
    get_predicado_herramienta(Herramienta, Predicado),
    call(Predicado, Datos, Resultado),
    set_estado_tarea(Tarea, completada, Tarea1),
    set_resultado_tarea(Tarea1, Resultado, TareaNueva),
    get_id_tarea(Tarea, IdTarea),
    get_memoria_agente(Agente, Memoria),
    get_ventana_agente(Agente, Ventana),
    recortarMemoria([IdTarea | Memoria], Ventana, MemoriaNueva),
    set_memoria_agente(Agente, MemoriaNueva, AgenteNuevo),
    get_nombre_agente(Agente, NombreAgente),
    format(string(Texto), Formato, [IdTarea, NombreAgente]), % el formato lleva ~w para el id y el nombre
    actualizarPlataforma(Plataforma, TareaNueva, AgenteNuevo, Texto, PlataformaSalida).

%Cabecera: evaluarSituacion(Plataforma, IdTarea, Agente, Costo, Situacion)/5
%Descripcion: dice si queda sin presupuesto, con calidad baja o con calidad buena
%Dom: Plataforma (plataforma) X IdTarea (int) X Agente (agente) X Costo (int)
%Rec: Situacion (atomo)
%Estrategia: no aplica
evaluarSituacion(_, _, Agente, Costo, sinPresupuesto) :-
    get_tokens_agente(Agente, Tokens),
    Tokens < Costo.
evaluarSituacion(Plataforma, IdTarea, Agente, Costo, Nivel) :-
    get_tokens_agente(Agente, Tokens),
    Tokens >= Costo,
    calcularNivelCalidad(Plataforma, IdTarea, 1, Nivel).

%Cabecera: ejecutarSegunSituacion(Situacion, Plataforma, Tarea, Agente, Herramienta, Costo, PlataformaSalida)/7
%Descripcion: ejecuta la tarea segun la situacion
%Dom: Situacion (atomo) X Plataforma (plataforma) X Tarea (tarea) X Agente (agente) X Herramienta (herramienta) X Costo (int)
%Rec: PlataformaSalida (plataforma)
%Estrategia: no aplica
ejecutarSegunSituacion(sinPresupuesto, Plataforma, Tarea, Agente, _, _, PlataformaSalida) :-
    set_estado_agente(Agente, agotado, AgenteNuevo), % no gasta tokens
    get_id_tarea(Tarea, IdTarea),
    format(string(Texto), "tarea ~w fallida (sin presupuesto)", [IdTarea]),
    marcarTareaFallida(Plataforma, Tarea, AgenteNuevo, "sin presupuesto", Texto, PlataformaSalida).
ejecutarSegunSituacion(baja, Plataforma, Tarea, Agente, _, Costo, PlataformaSalida) :-
    gastarTokens(Agente, Costo, AgenteNuevo),
    get_id_tarea(Tarea, IdTarea),
    format(string(Texto), "tarea ~w fallida (resultado insatisfactorio)", [IdTarea]),
    marcarTareaFallida(Plataforma, Tarea, AgenteNuevo, "resultado insatisfactorio", Texto, PlataformaSalida).
ejecutarSegunSituacion(buena, Plataforma, Tarea, Agente, Herramienta, Costo, PlataformaSalida) :-
    gastarTokens(Agente, Costo, AgenteNuevo),
    marcarTareaCompletada(Plataforma, Tarea, AgenteNuevo, Herramienta,
                          "tarea ~w completada por ~w", PlataformaSalida).

%Cabecera: ejecutarTarea(Plataforma, IdTarea, PlataformaSalida)/3
%Descripcion: ejecuta una tarea asignada, que queda completada o fallida
%Dom: Plataforma (plataforma) X IdTarea (int)
%Rec: PlataformaSalida (plataforma)
%Estrategia: no aplica
ejecutarTarea(Plataforma, IdTarea, PlataformaSalida) :-
    buscarTarea(Plataforma, IdTarea, Tarea), % si no existe, falla
    get_estado_tarea(Tarea, asignada),
    get_agente_tarea(Tarea, IdAgente),
    get_agentes_plataforma(Plataforma, Agentes),
    buscarAgente(Agentes, IdAgente, Agente),
    elegirHerramienta(Agente, Tarea, Herramienta),
    calcularCostoEjecucion(Agente, Tarea, Herramienta, Costo),
    evaluarSituacion(Plataforma, IdTarea, Agente, Costo, Situacion),
    ejecutarSegunSituacion(Situacion, Plataforma, Tarea, Agente, Herramienta, Costo, PlataformaSalida).















/* RF12 reflexionarTarea */

/* Funciones auxiliares */

%Cabecera: reflexionarSegunNivel(Nivel, Plataforma, Tarea, Agente, Herramienta, PlataformaSalida)/6
%Descripcion: la tarea queda fallida o completada segun la calidad de la reflexion
%Dom: Nivel (atomo) X Plataforma (plataforma) X Tarea (tarea) X Agente (agente) X Herramienta (herramienta)
%Rec: PlataformaSalida (plataforma)
%Estrategia: no aplica
reflexionarSegunNivel(baja, Plataforma, Tarea, Agente, _, PlataformaSalida) :-
    get_id_tarea(Tarea, IdTarea),
    get_nombre_agente(Agente, NombreAgente),
    format(string(Texto), "tarea ~w reflexionada por ~w: fallida", [IdTarea, NombreAgente]),
    marcarTareaFallida(Plataforma, Tarea, Agente, "resultado insatisfactorio tras reflexionar", Texto, PlataformaSalida).
reflexionarSegunNivel(buena, Plataforma, Tarea, Agente, Herramienta, PlataformaSalida) :-
    marcarTareaCompletada(Plataforma, Tarea, Agente, Herramienta,
                          "tarea ~w reflexionada por ~w: completada", PlataformaSalida).

%Cabecera: reflexionarTarea(Plataforma, IdTarea, PlataformaSalida)/3
%Descripcion: el agente reintenta una tarea que fallo por calidad y paga de nuevo
%Dom: Plataforma (plataforma) X IdTarea (int)
%Rec: PlataformaSalida (plataforma)
%Estrategia: no aplica
reflexionarTarea(Plataforma, IdTarea, PlataformaSalida) :-
    buscarTarea(Plataforma, IdTarea, Tarea), % si no existe, falla
    get_estado_tarea(Tarea, fallida),
    get_resultado_tarea(Tarea, "resultado insatisfactorio"),
    get_agente_tarea(Tarea, IdAgente),
    get_agentes_plataforma(Plataforma, Agentes),
    buscarAgente(Agentes, IdAgente, Agente),
    agenteDisponible(Agente),
    elegirHerramienta(Agente, Tarea, Herramienta),
    calcularCostoEjecucion(Agente, Tarea, Herramienta, Costo),
    get_tokens_agente(Agente, Tokens),
    Tokens >= Costo, % si no le alcanza, falla
    gastarTokens(Agente, Costo, AgenteNuevo),
    calcularNivelCalidad(Plataforma, IdTarea, 2, Nivel),
    reflexionarSegunNivel(Nivel, Plataforma, Tarea, AgenteNuevo, Herramienta, PlataformaSalida).













/* RF13 delegarTarea */

/* Funciones auxiliares */

%Cabecera: verificarSubordinadoDirecto(Agente, IdSubordinado)/2
%Descripcion: verifica que el id este en la lista de subordinados del agente
%Dom: Agente (agente) X IdSubordinado (int)
%Rec: booleano
%Estrategia: no aplica
verificarSubordinadoDirecto(Agente, IdSubordinado) :-
    get_subordinados_agente(Agente, Subordinados),
    member(IdSubordinado, Subordinados).

%Cabecera: verificarSubordinadoApto(Tarea, Subordinado)/2
%Descripcion: verifica que el subordinado este disponible y tenga herramienta utilizable
%Dom: Tarea (tarea) X Subordinado (agente)
%Rec: booleano
%Estrategia: no aplica
verificarSubordinadoApto(Tarea, Subordinado) :-
    agenteDisponible(Subordinado),
    herramientaUtilizable(Tarea, Subordinado).

%Cabecera: actualizarSubordinado(Plataforma, Subordinado, PlataformaSalida)/3
%Descripcion: pone al subordinado ocupado en la lista de agentes
%Dom: Plataforma (plataforma) X Subordinado (agente)
%Rec: PlataformaSalida (plataforma)
%Estrategia: no aplica
actualizarSubordinado(Plataforma, Subordinado, PlataformaSalida) :-
    set_estado_agente(Subordinado, ocupado, SubordinadoNuevo),
    get_agentes_plataforma(Plataforma, Agentes),
    reemplazarAgente(Agentes, SubordinadoNuevo, AgentesNuevos),
    set_agentes_plataforma(Plataforma, AgentesNuevos, PlataformaSalida).

%Cabecera: delegarTarea(Plataforma, IdTarea, IdSubordinado, PlataformaSalida)/4
%Descripcion: el agente asignado entrega la tarea a uno de sus subordinados
%Dom: Plataforma (plataforma) X IdTarea (int) X IdSubordinado (int)
%Rec: PlataformaSalida (plataforma)
%Estrategia: no aplica
delegarTarea(Plataforma, IdTarea, IdSubordinado, PlataformaSalida) :-
    buscarTarea(Plataforma, IdTarea, Tarea), % si no existe, falla
    get_estado_tarea(Tarea, asignada),
    get_agente_tarea(Tarea, IdAgente),
    get_agentes_plataforma(Plataforma, Agentes),
    buscarAgente(Agentes, IdAgente, Agente),
    buscarAgente(Agentes, IdSubordinado, Subordinado),
    verificarSubordinadoDirecto(Agente, IdSubordinado),
    verificarSubordinadoApto(Tarea, Subordinado),
    costoDelegacion(Costo),
    get_tokens_agente(Agente, Tokens),
    Tokens >= Costo, % si no le alcanza, falla
    gastarTokens(Agente, Costo, AgenteNuevo), % queda disponible o agotado
    set_agente_tarea(Tarea, IdSubordinado, TareaNueva),
    get_nombre_agente(Agente, NombreAgente),
    get_nombre_agente(Subordinado, NombreSubordinado),
    format(string(Texto), "tarea ~w delegada de ~w a ~w", [IdTarea, NombreAgente, NombreSubordinado]),
    actualizarPlataforma(Plataforma, TareaNueva, AgenteNuevo, Texto, Plataforma1),
    actualizarSubordinado(Plataforma1, Subordinado, PlataformaSalida).














    


/* RF14 ejecutarCiclo */

/* Funciones auxiliares */

%Cabecera: obtenerIdsCola(Plataforma, Ids)/2
%Descripcion: entrega los ids de todas las tareas de la cola, en su orden
%Dom: Plataforma (plataforma)
%Rec: Ids (lista de int)
%Estrategia: recursion natural
obtenerIdsCola(Plataforma, Ids) :-
    get_cola_plataforma(Plataforma, Cola),
    obtenerIds(Cola, Ids).

%Cabecera: obtenerIds(Tareas, Ids)/2
%Descripcion: entrega los ids de una lista de tareas
%Dom: Tareas (lista de tarea)
%Rec: Ids (lista de int)
%Estrategia: recursion natural
obtenerIds([], []).
obtenerIds([Tarea | Resto], [Id | IdsResto]) :-
    get_id_tarea(Tarea, Id),
    obtenerIds(Resto, IdsResto).

%Cabecera: obtenerIdsAsignadas(Plataforma, Ids)/2
%Descripcion: entrega los ids de las tareas asignadas, en el orden de la cola
%Dom: Plataforma (plataforma)
%Rec: Ids (lista de int)
%Estrategia: recursion natural
obtenerIdsAsignadas(Plataforma, Ids) :-
    get_cola_plataforma(Plataforma, Cola),
    filtrarAsignadas(Cola, Ids).

%Cabecera: filtrarAsignadas(Tareas, Ids)/2
%Descripcion: deja solo los ids de las tareas que estan asignadas
%Dom: Tareas (lista de tarea)
%Rec: Ids (lista de int)
%Estrategia: recursion natural
filtrarAsignadas([], []).
filtrarAsignadas([Tarea | Resto], [Id | IdsResto]) :-
    get_estado_tarea(Tarea, asignada),
    get_id_tarea(Tarea, Id),
    filtrarAsignadas(Resto, IdsResto).
filtrarAsignadas([Tarea | Resto], Ids) :-
    get_estado_tarea(Tarea, Estado),
    Estado \== asignada,
    filtrarAsignadas(Resto, Ids).

%Cabecera: intentarPaso(Paso, Plataforma, IdTarea, PlataformaSalida)/4
%Descripcion: aplica el paso a la tarea, y si falla deja la plataforma igual
%Dom: Paso (nombre de predicado de aridad 3) X Plataforma (plataforma) X IdTarea (int)
%Rec: PlataformaSalida (plataforma)
%Estrategia: no aplica
intentarPaso(Paso, Plataforma, IdTarea, PlataformaSalida) :-
    (   call(Paso, Plataforma, IdTarea, PlataformaNueva)
    ->  PlataformaSalida = PlataformaNueva
    ;   PlataformaSalida = Plataforma
    ).

%Cabecera: aplicarPaso(Paso, Plataforma, Ids, PlataformaSalida)/4
%Descripcion: aplica el paso a cada id, cada tarea sobre la plataforma que dejo la anterior
%Dom: Paso (nombre de predicado de aridad 3) X Plataforma (plataforma) X Ids (lista de int)
%Rec: PlataformaSalida (plataforma)
%Estrategia: recursion de cola, la plataforma va en el acumulador
aplicarPaso(_, Plataforma, [], Plataforma).
aplicarPaso(Paso, Plataforma, [IdTarea | Resto], PlataformaSalida) :-
    intentarPaso(Paso, Plataforma, IdTarea, PlataformaNueva),
    aplicarPaso(Paso, PlataformaNueva, Resto, PlataformaSalida).

%Cabecera: planificarSiEsPesada(Plataforma, IdTarea, PlataformaSalida)/3
%Descripcion: planifica la tarea si su complejidad supera la maxima
%Dom: Plataforma (plataforma) X IdTarea (int)
%Rec: PlataformaSalida (plataforma)
%Estrategia: no aplica
planificarSiEsPesada(Plataforma, IdTarea, PlataformaSalida) :-
    buscarTarea(Plataforma, IdTarea, Tarea),
    get_complejidad_tarea(Tarea, Complejidad),
    complejidadMaxima(Maxima),
    Complejidad > Maxima,
    Partes is (Complejidad + Maxima - 1) // Maxima, % redondea hacia arriba
    planificarTarea(Plataforma, IdTarea, Partes, PlataformaSalida).

%Cabecera: crearTareaEscalada(Tarea, TareaNueva)/2
%Descripcion: crea la tarea pendiente, con prioridad 1, sin agente y sin resultado
%Dom: Tarea (tarea)
%Rec: TareaNueva (tarea)
%Estrategia: no aplica
crearTareaEscalada(Tarea, TareaNueva) :-
    get_id_tarea(Tarea, Id),
    get_descripcion_tarea(Tarea, Descripcion),
    get_rol_tarea(Tarea, Rol),
    get_herramienta_tarea(Tarea, Herramienta),
    get_datos_tarea(Tarea, Datos),
    get_complejidad_tarea(Tarea, Complejidad),
    tarea(Id, Descripcion, Rol, Herramienta, Datos, Complejidad, 1, TareaNueva).

%Cabecera: escalarTarea(Plataforma, IdTarea, PlataformaSalida)/3
%Descripcion: si la tarea sigue fallida y su agente tiene supervisor, vuelve a la cola
%Dom: Plataforma (plataforma) X IdTarea (int)
%Rec: PlataformaSalida (plataforma)
%Estrategia: no aplica
escalarTarea(Plataforma, IdTarea, PlataformaSalida) :-
    buscarTarea(Plataforma, IdTarea, Tarea),
    get_estado_tarea(Tarea, fallida),
    get_agente_tarea(Tarea, IdAgente),
    get_agentes_plataforma(Plataforma, Agentes),
    buscarAgente(Agentes, IdAgente, Agente),
    get_supervisor_agente(Agente, Supervisor),
    Supervisor \== [], % sin supervisor queda fallida
    crearTareaEscalada(Tarea, TareaNueva),
    get_cola_plataforma(Plataforma, Cola),
    quitarTarea(Cola, IdTarea, ColaSinTarea),
    set_cola_plataforma(Plataforma, ColaSinTarea, Plataforma1),
    encolarTarea(Plataforma1, TareaNueva, Plataforma2),
    get_ciclo_plataforma(Plataforma, Ciclo),
    get_nombre_agente(Agente, NombreAgente),
    format(string(Evento), "ciclo ~w: tarea ~w escalada por ~w", [Ciclo, IdTarea, NombreAgente]),
    agregarHistorial(Plataforma2, Evento, PlataformaSalida).

%Cabecera: ejecutarCiclo(Plataforma, PlataformaSalida)/2
%Descripcion: ejecuta un ciclo: planifica, asigna, ejecuta, reflexiona y escala
%Dom: Plataforma (plataforma)
%Rec: PlataformaSalida (plataforma)
%Estrategia: no aplica
ejecutarCiclo(Plataforma, PlataformaSalida) :-
    get_ciclo_plataforma(Plataforma, Ciclo),
    get_maxciclos_plataforma(Plataforma, Maximo),
    Ciclo < Maximo, % si ya llego al maximo, falla
    CicloNuevo is Ciclo + 1,
    set_ciclo_plataforma(Plataforma, CicloNuevo, Plataforma1),
    obtenerIdsCola(Plataforma1, IdsPlanificar),
    aplicarPaso(planificarSiEsPesada, Plataforma1, IdsPlanificar, Plataforma2),
    obtenerIdsCola(Plataforma2, IdsAsignar),
    aplicarPaso(asignarTarea, Plataforma2, IdsAsignar, Plataforma3),
    obtenerIdsAsignadas(Plataforma3, IdsCiclo), % las tareas del ciclo
    aplicarPaso(ejecutarTarea, Plataforma3, IdsCiclo, Plataforma4),
    aplicarPaso(reflexionarTarea, Plataforma4, IdsCiclo, Plataforma5),
    aplicarPaso(escalarTarea, Plataforma5, IdsCiclo, PlataformaSalida).

















/* RF15 ejecutarPlataforma */

/* Funciones auxiliares */

%Cabecera: hayTrabajo(Tareas)/1
%Descripcion: verifica que quede alguna tarea pendiente o asignada
%Dom: Tareas (lista de tarea)
%Rec: booleano
%Estrategia: recursion de cola
hayTrabajo([Tarea | _]) :-
    get_estado_tarea(Tarea, Estado),
    member(Estado, [pendiente, asignada]).
hayTrabajo([Tarea | Resto]) :-
    get_estado_tarea(Tarea, Estado),
    \+ member(Estado, [pendiente, asignada]),
    hayTrabajo(Resto).

%Cabecera: ejecutarPlataforma(Plataforma, PlataformaSalida)/2
%Descripcion: ejecuta ciclos hasta que no quede trabajo o se llegue al maximo
%Dom: Plataforma (plataforma)
%Rec: PlataformaSalida (plataforma)
%Estrategia: recursion de cola, la plataforma pasa de un ciclo al siguiente
ejecutarPlataforma(Plataforma, PlataformaSalida) :-
    get_cola_plataforma(Plataforma, Cola),
    \+ hayTrabajo(Cola), % se revisa primero la cola
    get_ciclo_plataforma(Plataforma, Ciclo),
    format(string(Evento), "fin: cola vacía en el ciclo ~w", [Ciclo]),
    agregarHistorial(Plataforma, Evento, PlataformaSalida).
ejecutarPlataforma(Plataforma, PlataformaSalida) :-
    get_cola_plataforma(Plataforma, Cola),
    hayTrabajo(Cola),
    get_ciclo_plataforma(Plataforma, Ciclo),
    get_maxciclos_plataforma(Plataforma, Ciclo),
    agregarHistorial(Plataforma, "fin: máximo de ciclos alcanzado", PlataformaSalida).
ejecutarPlataforma(Plataforma, PlataformaSalida) :-
    get_cola_plataforma(Plataforma, Cola),
    hayTrabajo(Cola),
    get_ciclo_plataforma(Plataforma, Ciclo),
    get_maxciclos_plataforma(Plataforma, Maximo),
    Ciclo < Maximo,
    ejecutarCiclo(Plataforma, PlataformaNueva),
    ejecutarPlataforma(PlataformaNueva, PlataformaSalida).















/* RF16 consultarTarea */

/* Funciones auxiliares */

%Cabecera: obtenerResultadoVisible(ResultadoTarea, Resultado)/2
%Descripcion: entrega "sin resultado" si la tarea no tiene resultado
%Dom: ResultadoTarea (termino)
%Rec: Resultado (termino)
%Estrategia: no aplica
obtenerResultadoVisible([], "sin resultado").
obtenerResultadoVisible(ResultadoTarea, ResultadoTarea) :-
    ResultadoTarea \== [].

%Cabecera: consultarTarea(Plataforma, IdTarea, Estado, Resultado)/4
%Descripcion: relaciona cada tarea de la cola con su id, estado y resultado
%Dom: Plataforma (plataforma) X IdTarea (int) X Estado (atomo) X Resultado (termino)
%Rec: Estado (atomo) X Resultado (termino)
%Estrategia: backtracking
consultarTarea(Plataforma, IdTarea, Estado, Resultado) :-
    get_cola_plataforma(Plataforma, Cola),
    member(Tarea, Cola), % cada solucion es una tarea de la cola
    get_id_tarea(Tarea, IdTarea),
    get_estado_tarea(Tarea, Estado),
    get_resultado_tarea(Tarea, ResultadoTarea),
    obtenerResultadoVisible(ResultadoTarea, Resultado).


















/* RF17 imprimirPlataforma */

/* Funciones auxiliares */

%Cabecera: obtenerTextoSupervisor(Supervisor, Texto)/2
%Descripcion: entrega "ninguno" si el agente no tiene supervisor
%Dom: Supervisor (int o [])
%Rec: Texto (termino)
%Estrategia: no aplica
obtenerTextoSupervisor([], "ninguno").
obtenerTextoSupervisor(Supervisor, Supervisor) :-
    Supervisor \== [].

%Cabecera: obtenerTextoAgente(Agente, Texto)/2
%Descripcion: arma el texto de un agente
%Dom: Agente (agente)
%Rec: Texto (string)
%Estrategia: no aplica
obtenerTextoAgente(Agente, Texto) :-
    get_nombre_agente(Agente, Nombre),
    get_rol_agente(Agente, Rol),
    get_estado_agente(Agente, Estado),
    get_tokens_agente(Agente, Tokens),
    get_tokens_iniciales_agente(Agente, TokensIniciales),
    get_ventana_agente(Agente, Ventana),
    get_supervisor_agente(Agente, Supervisor),
    obtenerTextoSupervisor(Supervisor, TextoSupervisor),
    get_subordinados_agente(Agente, Subordinados),
    get_memoria_agente(Agente, Memoria),
    format(string(Texto),
           "Agente: ~w~n  -rol: ~w~n  -estado: ~w~n  -tokens: ~w/~w~n  -ventana: ~w~n  -supervisor: ~w~n  -subordinados: ~w~n  -memoria: ~w~n~n",
           [Nombre, Rol, Estado, Tokens, TokensIniciales, Ventana, TextoSupervisor, Subordinados, Memoria]).

%Cabecera: obtenerTextoAgenteTarea(Agente, Texto)/2
%Descripcion: entrega "ninguno" si la tarea no tiene agente
%Dom: Agente (int o [])
%Rec: Texto (termino)
%Estrategia: no aplica
obtenerTextoAgenteTarea([], "ninguno").
obtenerTextoAgenteTarea(Agente, Agente) :-
    Agente \== [].

%Cabecera: obtenerTextoTarea(Tarea, Texto)/2
%Descripcion: arma el texto de una tarea
%Dom: Tarea (tarea)
%Rec: Texto (string)
%Estrategia: no aplica
obtenerTextoTarea(Tarea, Texto) :-
    get_id_tarea(Tarea, Id),
    get_descripcion_tarea(Tarea, Descripcion),
    get_rol_tarea(Tarea, Rol),
    get_herramienta_tarea(Tarea, Herramienta),
    get_prioridad_tarea(Tarea, Prioridad),
    get_complejidad_tarea(Tarea, Complejidad),
    get_estado_tarea(Tarea, Estado),
    get_agente_tarea(Tarea, Agente),
    obtenerTextoAgenteTarea(Agente, TextoAgente),
    get_resultado_tarea(Tarea, Resultado),
    obtenerResultadoVisible(Resultado, TextoResultado),
    format(string(Texto),
           "Tarea: ~w~n  -descripcion: ~w~n  -rol: ~w~n  -herramienta: ~w~n  -prioridad: ~w~n  -complejidad: ~w~n  -estado: ~w~n  -agente: ~w~n  -resultado: ~w~n~n",
           [Id, Descripcion, Rol, Herramienta, Prioridad, Complejidad, Estado, TextoAgente, TextoResultado]).

%Cabecera: obtenerTextoAgentes(Agentes, TextoAcum, Texto)/3
%Descripcion: arma el texto de todos los agentes
%Dom: Agentes (lista de agente) X TextoAcum (string)
%Rec: Texto (string)
%Estrategia: recursion de cola, el texto va en el acumulador
obtenerTextoAgentes([], Texto, Texto).
obtenerTextoAgentes([Agente | Resto], TextoAcum, Texto) :-
    obtenerTextoAgente(Agente, TextoAgente),
    string_concat(TextoAcum, TextoAgente, TextoNuevo),
    obtenerTextoAgentes(Resto, TextoNuevo, Texto).

%Cabecera: obtenerTextoTareas(Tareas, TextoAcum, Texto)/3
%Descripcion: arma el texto de todas las tareas
%Dom: Tareas (lista de tarea) X TextoAcum (string)
%Rec: Texto (string)
%Estrategia: recursion de cola, el texto va en el acumulador
obtenerTextoTareas([], Texto, Texto).
obtenerTextoTareas([Tarea | Resto], TextoAcum, Texto) :-
    obtenerTextoTarea(Tarea, TextoTarea),
    string_concat(TextoAcum, TextoTarea, TextoNuevo),
    obtenerTextoTareas(Resto, TextoNuevo, Texto).

%Cabecera: obtenerTextoHistorial(Historial, TextoAcum, Texto)/3
%Descripcion: arma el texto del historial, un evento por linea
%Dom: Historial (lista de string) X TextoAcum (string)
%Rec: Texto (string)
%Estrategia: recursion de cola, el texto va en el acumulador
obtenerTextoHistorial([], Texto, Texto).
obtenerTextoHistorial([Evento | Resto], TextoAcum, Texto) :-
    format(string(Linea), "~w~n", [Evento]), % ~w para que no lleve comillas
    string_concat(TextoAcum, Linea, TextoNuevo),
    obtenerTextoHistorial(Resto, TextoNuevo, Texto).

%Cabecera: sumarGastoAgente(Agente, TotalAcum, TotalNuevo)/3
%Descripcion: suma lo que gasto el agente al total
%Dom: Agente (agente) X TotalAcum (int)
%Rec: TotalNuevo (int)
%Estrategia: no aplica
sumarGastoAgente(Agente, TotalAcum, TotalNuevo) :-
    get_tokens_iniciales_agente(Agente, TokensIniciales),
    get_tokens_agente(Agente, Tokens),
    TotalNuevo is TotalAcum + TokensIniciales - Tokens.

%Cabecera: calcularTokensGastados(Agentes, Total)/2
%Descripcion: suma los tokens gastados por todos los agentes
%Dom: Agentes (lista de agente)
%Rec: Total (int)
%Estrategia: orden superior
calcularTokensGastados(Agentes, Total) :-
    foldl(sumarGastoAgente, Agentes, 0, Total).

%Cabecera: imprimirPlataforma(Plataforma, String)/2
%Descripcion: arma un string de varias lineas que muestra la plataforma
%Dom: Plataforma (plataforma)
%Rec: String (string)
%Estrategia: no aplica
imprimirPlataforma(Plataforma, String) :-
    get_ciclo_plataforma(Plataforma, Ciclo),
    get_maxciclos_plataforma(Plataforma, Maximo),
    get_agentes_plataforma(Plataforma, Agentes),
    get_cola_plataforma(Plataforma, Cola),
    get_historial_plataforma(Plataforma, Historial),
    obtenerTextoAgentes(Agentes, "", TextoAgentes),
    obtenerTextoTareas(Cola, "", TextoTareas),
    obtenerTextoHistorial(Historial, "", TextoHistorial),
    calcularTokensGastados(Agentes, Gastados),
    format(string(String),
           "--- PLATAFORMA ---~nCiclo: ~w de ~w~n~n--- AGENTES ---~n~w~n--- TAREAS ---~n~w~nTokens gastados: ~w~n~n--- HISTORIAL ---~n~w",
           [Ciclo, Maximo, TextoAgentes, TextoTareas, Gastados, TextoHistorial]).












