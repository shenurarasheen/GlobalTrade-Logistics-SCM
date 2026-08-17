package lk.jiat.ee.service;

import jakarta.enterprise.context.RequestScoped;
import jakarta.persistence.EntityManager;
import jakarta.persistence.NoResultException;
import jakarta.persistence.PersistenceContext;
import lk.jiat.ee.entity.Role;
import lk.jiat.ee.entity.User;

import java.util.Collection;
import java.util.Collections;
import java.util.Optional;
import java.util.Set;
import java.util.stream.Collectors;

@RequestScoped
public class LoginService {
    @PersistenceContext(name = "GlobalTradePU")
    private EntityManager em;

    public Optional<User> findByUsername(String username) {
        try {
            return Optional.of(em.createNamedQuery("User.findByUsername", User.class)
                    .setParameter("username", username)
                    .getSingleResult());
        } catch (NoResultException e) {
            return Optional.empty();
        }
    }

    public boolean validate(String username, String password) {
        return findByUsername(username).map(user -> user.getHashedPassword().equals(password))
                .orElse(false);
    }

    public Set<String> getRoles(String username) {
        Set<Role> roles = findByUsername(username).map(User::getRoles)
                .orElse(Collections.emptySet());
        return roles.stream().map(Role::getName).collect(Collectors.toSet());
    }
}
