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

%Cabecera: buscarHerramienta(Herramientas, Nombre, Herramienta)/3
%Descripcion: busca la herramienta con ese nombre, sin distinguir mayusculas
%Dom: Herramientas (lista de herramienta) X Nombre (string)
%Rec: Herramienta (herramienta)
%Estrategia: recursion natural
buscarHerramienta([Herramienta | _], Nombre, Herramienta) :-
    get_nombre_herramienta(Herramienta, NombreH),
    string_lower(NombreH, Minuscula),
    string_lower(Nombre, Minuscula).
buscarHerramienta([Herramienta | Resto], Nombre, Encontrada) :-
    get_nombre_herramienta(Herramienta, NombreH),
    string_lower(NombreH, Minuscula1),
    string_lower(Nombre, Minuscula2),
    Minuscula1 \== Minuscula2,
    buscarHerramienta(Resto, Nombre, Encontrada).

%Cabecera: herramientaAUsar(Agente, Tarea, Herramienta)/3
%Descripcion: elige la herramienta que el agente usa para la tarea
%Dom: Agente (agente) X Tarea (tarea)
%Rec: Herramienta (herramienta)
%Estrategia: no aplica
herramientaAUsar(Agente, _, Herramienta) :-
    get_rol_agente(Agente, generico),
    get_herramientas_agente(Agente, [Herramienta | _]). % el generico usa la primera
herramientaAUsar(Agente, Tarea, Herramienta) :-
    get_rol_agente(Agente, Rol),
    Rol \== generico,
    get_herramientas_agente(Agente, Herramientas),
    get_herramienta_tarea(Tarea, Nombre),
    buscarHerramienta(Herramientas, Nombre, Herramienta).

%Cabecera: datosParaHerramienta(Plataforma, Tarea, Datos)/3
%Descripcion: entrega los datos de la tarea, o el resultado de la tarea de la que depende
%Dom: Plataforma (plataforma) X Tarea (tarea)
%Rec: Datos (termino)
%Estrategia: no aplica
datosParaHerramienta(Plataforma, Tarea, Datos) :-
    get_datos_tarea(Tarea, resultado(IdDependencia)),
    buscarTarea(Plataforma, IdDependencia, Otra),
    get_resultado_tarea(Otra, Datos).
datosParaHerramienta(_, Tarea, Datos) :-
    get_datos_tarea(Tarea, Datos),
    Datos \= resultado(_).

%Cabecera: calcularCosto(Agente, Tarea, Herramienta, Costo)/4
%Descripcion: costo de la herramienta mas complejidad mas largo de la memoria
%Dom: Agente (agente) X Tarea (tarea) X Herramienta (herramienta)
%Rec: Costo (int)
%Estrategia: no aplica
calcularCosto(Agente, Tarea, Herramienta, Costo) :-
    get_costo_herramienta(Herramienta, CostoH),
    get_complejidad_tarea(Tarea, Complejidad),
    get_memoria_agente(Agente, Memoria),
    length(Memoria, Largo),
    Costo is CostoH + Complejidad + Largo.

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

%Cabecera: estadoTokens(Tokens, Estado)/2
%Descripcion: agotado si no quedan tokens, disponible si quedan
%Dom: Tokens (int)
%Rec: Estado (atomo)
%Estrategia: no aplica
estadoTokens(0, agotado).
estadoTokens(Tokens, disponible) :-
    Tokens > 0.

%Cabecera: gastarTokens(Agente, Costo, AgenteNuevo)/3
%Descripcion: el agente gasta el costo y queda disponible o agotado
%Dom: Agente (agente) X Costo (int)
%Rec: AgenteNuevo (agente)
%Estrategia: no aplica
gastarTokens(Agente, Costo, AgenteNuevo) :-
    get_tokens_agente(Agente, Tokens),
    NuevosTokens is Tokens - Costo,
    set_tokens_agente(Agente, NuevosTokens, Agente1),
    estadoTokens(NuevosTokens, Estado),
    set_estado_agente(Agente1, Estado, AgenteNuevo).

%Cabecera: calidadTarea(Plataforma, IdTarea, Q)/3
%Descripcion: calidad de la ejecucion con el ciclo actual
%Dom: Plataforma (plataforma) X IdTarea (int)
%Rec: Q (int)
%Estrategia: no aplica
calidadTarea(Plataforma, IdTarea, Q) :-
    get_seed_plataforma(Plataforma, Seed),
    get_ciclo_plataforma(Plataforma, Ciclo),
    calidad(Seed, IdTarea, Ciclo, 1, Q).

%Cabecera: actualizarPlataforma(Plataforma, TareaNueva, AgenteNuevo, Evento, PlataformaSalida)/5
%Descripcion: pone la tarea y el agente nuevos en la plataforma y agrega el evento
%Dom: Plataforma (plataforma) X TareaNueva (tarea) X AgenteNuevo (agente) X Evento (string)
%Rec: PlataformaSalida (plataforma)
%Estrategia: no aplica
actualizarPlataforma(Plataforma, TareaNueva, AgenteNuevo, Evento, PlataformaSalida) :-
    get_cola_plataforma(Plataforma, Cola),
    reemplazarTarea(Cola, TareaNueva, ColaNueva),
    get_agentes_plataforma(Plataforma, Agentes),
    reemplazarAgente(Agentes, AgenteNuevo, AgentesNuevos),
    set_cola_plataforma(Plataforma, ColaNueva, Plataforma1),
    set_agentes_plataforma(Plataforma1, AgentesNuevos, Plataforma2),
    agregarHistorial(Plataforma2, Evento, PlataformaSalida).

%Cabecera: tareaSinPresupuesto(Plataforma, Tarea, Agente, PlataformaSalida)/4
%Descripcion: la tarea falla por falta de tokens y el agente queda agotado sin gastar
%Dom: Plataforma (plataforma) X Tarea (tarea) X Agente (agente)
%Rec: PlataformaSalida (plataforma)
%Estrategia: no aplica
tareaSinPresupuesto(Plataforma, Tarea, Agente, PlataformaSalida) :-
    set_estado_tarea(Tarea, fallida, Tarea1),
    set_resultado_tarea(Tarea1, "sin presupuesto", TareaNueva),
    set_estado_agente(Agente, agotado, AgenteNuevo),
    get_id_tarea(Tarea, IdTarea),
    get_ciclo_plataforma(Plataforma, Ciclo),
    format(string(Evento), "ciclo ~w: tarea ~w fallida (sin presupuesto)", [Ciclo, IdTarea]),
    actualizarPlataforma(Plataforma, TareaNueva, AgenteNuevo, Evento, PlataformaSalida).

%Cabecera: tareaCalidadBaja(Plataforma, Tarea, AgenteNuevo, PlataformaSalida)/4
%Descripcion: la tarea falla por calidad baja, el agente ya gasto los tokens
%Dom: Plataforma (plataforma) X Tarea (tarea) X AgenteNuevo (agente)
%Rec: PlataformaSalida (plataforma)
%Estrategia: no aplica
tareaCalidadBaja(Plataforma, Tarea, AgenteNuevo, PlataformaSalida) :-
    set_estado_tarea(Tarea, fallida, Tarea1),
    set_resultado_tarea(Tarea1, "resultado insatisfactorio", TareaNueva),
    get_id_tarea(Tarea, IdTarea),
    get_ciclo_plataforma(Plataforma, Ciclo),
    format(string(Evento), "ciclo ~w: tarea ~w fallida (resultado insatisfactorio)", [Ciclo, IdTarea]),
    actualizarPlataforma(Plataforma, TareaNueva, AgenteNuevo, Evento, PlataformaSalida).

%Cabecera: tareaValida(Plataforma, Tarea, Agente, Herramienta, PlataformaSalida)/5
%Descripcion: completa la tarea y la guarda en la memoria del agente
%Dom: Plataforma (plataforma) X Tarea (tarea) X Agente (agente) X Herramienta (herramienta)
%Rec: PlataformaSalida (plataforma)
%Estrategia: no aplica
tareaValida(Plataforma, Tarea, Agente, Herramienta, PlataformaSalida) :-
    datosParaHerramienta(Plataforma, Tarea, Datos),
    get_predicado_herramienta(Herramienta, Predicado),
    call(Predicado, Datos, Resultado),
    set_estado_tarea(Tarea, completada, Tarea1),
    set_resultado_tarea(Tarea1, Resultado, TareaNueva),
    get_id_tarea(Tarea, IdTarea),
    get_memoria_agente(Agente, Memoria),
    get_ventana_agente(Agente, Ventana),
    recortarMemoria([IdTarea | Memoria], Ventana, MemoriaNueva),
    set_memoria_agente(Agente, MemoriaNueva, AgenteNuevo),
    get_ciclo_plataforma(Plataforma, Ciclo),
    get_nombre_agente(Agente, Nombre),
    format(string(Evento), "ciclo ~w: tarea ~w completada por ~w", [Ciclo, IdTarea, Nombre]),
    actualizarPlataforma(Plataforma, TareaNueva, AgenteNuevo, Evento, PlataformaSalida).

%Cabecera: ejecutarSegun(Plataforma, Tarea, Agente, Herramienta, Costo, PlataformaSalida)/6
%Descripcion: ejecuta la tarea segun los tokens y la calidad
%Dom: Plataforma (plataforma) X Tarea (tarea) X Agente (agente) X Herramienta (herramienta) X Costo (int)
%Rec: PlataformaSalida (plataforma)
%Estrategia: no aplica
ejecutarSegun(Plataforma, Tarea, Agente, _, Costo, PlataformaSalida) :-
    get_tokens_agente(Agente, Tokens),
    Tokens < Costo, % sin presupuesto
    tareaSinPresupuesto(Plataforma, Tarea, Agente, PlataformaSalida).
ejecutarSegun(Plataforma, Tarea, Agente, _, Costo, PlataformaSalida) :-
    get_tokens_agente(Agente, Tokens),
    Tokens >= Costo,
    get_id_tarea(Tarea, IdTarea),
    calidadTarea(Plataforma, IdTarea, Q),
    umbralCalidad(Umbral),
    Q < Umbral, % calidad baja
    gastarTokens(Agente, Costo, AgenteNuevo),
    tareaCalidadBaja(Plataforma, Tarea, AgenteNuevo, PlataformaSalida).
ejecutarSegun(Plataforma, Tarea, Agente, Herramienta, Costo, PlataformaSalida) :-
    get_tokens_agente(Agente, Tokens),
    Tokens >= Costo,
    get_id_tarea(Tarea, IdTarea),
    calidadTarea(Plataforma, IdTarea, Q),
    umbralCalidad(Umbral),
    Q >= Umbral, % caso valido
    gastarTokens(Agente, Costo, AgenteNuevo),
    tareaValida(Plataforma, Tarea, AgenteNuevo, Herramienta, PlataformaSalida).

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
    herramientaAUsar(Agente, Tarea, Herramienta),
    calcularCosto(Agente, Tarea, Herramienta, Costo),
    ejecutarSegun(Plataforma, Tarea, Agente, Herramienta, Costo, PlataformaSalida).
