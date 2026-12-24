function upd --description 'Update system (repo, AUR, Flatpak); asks before removing orphans'
    paru -Syu; or return

    set -l orphans (pacman -Qdtq)
    if test (count $orphans) -gt 0
        echo
        echo "Orphaned packages (installed as dependencies, no longer required):"
        printf '  %s\n' $orphans
        read -l -P 'Remove them? [y/N] ' answer
        if string match -qir '^y(es)?$' -- "$answer"
            sudo pacman -Rns $orphans
        else
            echo "Kept."
        end
    end

    if type -q flatpak
        flatpak update; or return
        read -l -P 'Also remove unused Flatpak runtimes? [y/N] ' answer
        if string match -qir '^y(es)?$' -- "$answer"
            flatpak uninstall --unused
        end
    end
end
