package edu.kirkwood.controller;

import edu.kirkwood.dao.MovieDAO;
import edu.kirkwood.dao.MovieDAOFactory;
import edu.kirkwood.model.json.MovieSearchResult;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;

import java.util.List;

@Controller
public class MovieController {

    @GetMapping("/")
    public String form() {
        return "index";
    }

    @GetMapping("/search")
    public String search(@RequestParam String title, Model model) {
        MovieDAO<MovieSearchResult> movieDAO = MovieDAOFactory.getMovieDAO();
        List<MovieSearchResult> movies = movieDAO.search(title);
        model.addAttribute("movies", movies);
        model.addAttribute("title", title);
        return "results";
    }

}
