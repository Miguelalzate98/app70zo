# 70zo · Configurar la sincronización (Supabase)

Con esto, los 2 o 3 celulares de la discoteca tienen los mismos datos. Se hace una sola vez, desde el computador, y toma unos 15 minutos.

## 1. Crear el proyecto en Supabase

1. Entra a **supabase.com** y crea una cuenta gratuita (puedes usar tu correo o GitHub).
2. **New project**:
   - Name: `70zo`
   - Database Password: inventa una y guárdala (no la usa la app, pero Supabase la pide).
   - Region: **East US (North Virginia)** o la más cercana a Colombia.
   - Plan: **Free**.
3. Espera 1 o 2 minutos a que el proyecto quede listo.

## 2. Crear las tablas

1. En el menú izquierdo: **SQL Editor → New query**.
2. Abre el archivo `supabase/esquema.sql` (está en la carpeta del proyecto), copia todo su contenido y pégalo.
3. Dale **Run**. Debe decir *Success. No rows returned*.

Si algún día actualizas 70zo y el LEEME lo indica, repite este paso con el `esquema.sql` nuevo: se puede ejecutar varias veces sin dañar los datos.

## 3. Crear la cuenta de la discoteca

Todos los celulares usan la misma cuenta. Es distinta de los usuarios con PIN: esta cuenta solo conecta el celular con la nube.

1. Menú izquierdo: **Authentication → Users → Add user → Create new user**.
2. Escribe un correo (puede ser el tuyo) y una contraseña segura. Marca **Auto Confirm User**.
3. Ahora cierra la puerta a extraños: **Authentication → Sign In / Providers → Email** y **desactiva "Allow new users to sign up"**. Guarda.

Con esto, solo quien tenga ese correo y contraseña puede leer o cambiar los datos.

## 4. Copiar los datos de conexión

**Project Settings → API** (o **Data API**):

- **Project URL**: algo como `https://abcdefgh.supabase.co`
- **anon public** (en *Project API keys*): una clave larga que empieza por `eyJ...`

Es más fácil copiarlos desde el computador y enviártelos al celular por WhatsApp o correo.

## 5. Vincular el primer celular

Usa el celular que tiene los datos buenos (el que has venido usando):

1. En 70zo: **Más → Sincronización**.
2. Pega la **Project URL** y la **clave anon public**, y escribe el **correo y contraseña** de la cuenta del paso 3.
3. **Vincular este celular**. Como la nube está vacía, este celular sube todo lo que tiene.

## 6. Vincular los demás celulares

1. Instala 70zo en el otro celular.
2. Al abrir, te pedirá crear un administrador: **crea uno cualquiera** (por ejemplo "temporal" con PIN 2580). Se borrará en el siguiente paso.
3. **Más → Sincronización**, los mismos 4 datos y **Vincular**.
4. La app avisa que la nube ya tiene datos y que se reemplazarán los del celular. Confirma.
5. Vuelve a la pantalla de PIN: ahora aparecen los usuarios de la discoteca. Entra con tu PIN de siempre.

## Cómo funciona

- Cada celular **funciona sin internet**. Lo que se registra sin conexión queda "por subir" y se sube cuando vuelve.
- Se sincroniza **sola cada 2 minutos** mientras la app está abierta y **cada vez que vuelves a la app**. También hay un botón **Sincronizar ahora**.
- Compras, salidas y conteos de todos los celulares se juntan: el stock es la suma de los movimientos, así que nada se pierde ni se duplica.
- Si dos celulares cambian lo mismo (por ejemplo, el precio de un producto), queda el cambio más reciente.
- **Haz el cierre de cada noche en un solo celular**, idealmente con internet, para que los demás lo reciban enseguida.

## Problemas comunes

| Mensaje | Qué hacer |
|---|---|
| Invalid login credentials | Revisa el correo y la contraseña de la cuenta del paso 3 |
| Faltan tablas en Supabase | Repite el paso 2 |
| Sin conexión a internet | Nada: se reintenta sola cuando haya conexión |
| La dirección debe empezar por https:// | Copia la Project URL completa |

En el plan gratuito, Supabase **pausa el proyecto si pasa 7 días sin uso**. Si la discoteca cierra una temporada, al volver entra a supabase.com y dale **Restore project**.
