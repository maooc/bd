# bd

#### Description
Quickly go back to a specific parent directory in bash instead of typing "cd ../../.." redundantly.

---

**Installation**

***For OS X/macOS***

Using [MacPorts](https://ports.macports.org/port/bd):

```bash
sudo port install bd
```

***For Debian/Ubuntu***

Packages available here:

https://tracker.debian.org/pkg/bd

https://launchpad.net/ubuntu/+source/bd

***For Arch Linux***

AUR packages available here:

https://aur.archlinux.org/packages/bd

https://aur.archlinux.org/packages/bd-git

***For other OS***

```shell
wget --no-check-certificate -O /usr/local/bin/bd https://raw.github.com/vigneshwaranr/bd/master/bd
chmod +rx /usr/local/bin/bd
echo 'alias bd=". bd -si"' >> ~/.bashrc
source ~/.bashrc

# If you need autocomplete support, follow these two steps
wget -O /etc/bash_completion.d/bd https://raw.github.com/vigneshwaranr/bd/master/bash_completion.d/bd
source /etc/bash_completion.d/bd
```

To enable case-sensitive directory name matching, use `-s` instead of `-si` in the alias.

---

**How to use:**

If you are in this path `/home/user/project/src/org/main/site/utils/file/reader/whatever`
and you want to go to `site` directory quickly, 

then just type:
     `bd site`

In fact, You can simply type <code>bd *\<starting few letters\>*</code> like `bd s` or `bd si`

If there are more than one directories with same name up in the hierarchy, bd will take you to the closest. (Not considering the immediate parent.)

---

**Options:**

* `-s` - Match by prefix (e.g., `bd -s sit` matches `site`)
* `-si` - Case-insensitive prefix match (e.g., `bd -si SIT` matches `Site`)
* `-l` - List all matching parent directories without changing directory
* `-n NUM` - Jump to the Nth matching directory (1-based index)

---

**New Features:**

**1. List all matching directories (`-l`)**

Use `-l` to see all matching parent directories before deciding where to jump:

```bash
$ bd -l s
Found 2 matching directories:
  1) /home/user/project/src/
  2) /home/user/project/src/org/main/site/
```

**2. Jump to specific match (`-n`)**

When there are multiple matches, use `-n` to jump to a specific one:

```bash
# Jump to the first 'src' directory found (farthest from current)
$ bd -n 1 src

# Jump to the second 'src' directory (closer to current)
$ bd -n 2 src

# Combine with prefix matching
$ bd -s s -n 2
```

**3. Enhanced error messages**

When no match is found, bd now provides helpful suggestions:

```bash
$ bd xyz
No matching parent directory found for 'xyz'.

Suggestions:
  - Use 'bd -s xyz' to match by prefix
  - Use 'bd -si xyz' for case-insensitive prefix matching
  - Use 'bd -l xyz' to list all matching directories
```

---

**Other uses:**

Using bd within backticks (<code>\`bd \<letter(s)\>\`</code>) prints out the path without changing the current directory.

You can take advantage of that by combining <code>\`bd \<letter(s)\>\`</code> with other commands such as ls, ln, echo, zip, tar etc..

**Example:**

1. If you just want to list the contents of a parent directory,
   without going there, then you can use:
		<code>ls \`bd p\`</code>
   in the given example, it will list the contents of 
             `/home/user/project/`

2. If you want to execute a file somewhere in a parent directory,
            <code>\`bd p\`/build.sh</code>
   will execute `/home/user/project/build.sh` while not changing the
   current directory.

3. If you reside in `/home/user/project/src/org/main/site/utils/file/reader/whatever`
   and want to change to `/home/user/project/test`, then try
            <code>cd \`bd p\`/test</code>

4. List all matching directories to see your options:
            <code>bd -l s</code>
   then jump to a specific one:
            <code>bd -s s -n 2</code>

---

**Screenshot:**
![bd screenshot](https://raw.github.com/vigneshwaranr/bd/master/screenshot/bd.png "Screenshot that shows some of several ways to use bd")


---

**Thanks:**
* [@jaysh](https://github.com/jaysh) - Autocomplete support
* [@rmhsilva](https://github.com/rmhsilva) - Case-Insensitive directory name matching
* [@janosgyerik](https://github.com/janosgyerik) - Test cases, BSD support
* [@phls](https://github.com/phls) - Packaging bd for Debian
