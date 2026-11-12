
package edu.kirkwood.view;

import edu.kirkwood.dao.sql.SQLDestinationDAO;
import edu.kirkwood.dao.sql.SQLMovieDAO;
import edu.kirkwood.model.sql.DestinationEntity;
import edu.kirkwood.model.sql.MovieEntity;

import java.util.List;

import static edu.kirkwood.view.UIUtility.printMenu;
import static edu.kirkwood.view.UserInput.getInt;
import static edu.kirkwood.view.UserInput.getString;

public class MainMenu {

    /**
     * Displays the main menu and processes selections until the user quits.
     *
     * @param movieDAO DAO used to search for movies
     * @param destinationDAO DAO used to search for destinations
     */
    public static void show(SQLMovieDAO movieDAO, SQLDestinationDAO destinationDAO) {
        String[] menuItems = {
                "Search Movies",
                "Search Travel Destinations",
                "Quit"
        };

        while (true) {
            printMenu("Main Menu", menuItems);
            int choice = getInt("Choose an option", true, 1, menuItems.length);

            switch (choice) {
                case 1:
                    String title = getString("Enter a movie title");
                    List<MovieEntity> movies = movieDAO.search(title);

                    if (movies.isEmpty()) {
                        Messages.noMoviesFound(title);
                    } else {
                        movies.forEach(System.out::println);
                    }
                    break;

                case 2:
                    String country = getString("Enter a country name");
                    List<DestinationEntity> destinations = destinationDAO.search(country);

                    if (destinations.isEmpty()) {
                        Messages.noDestinationsFound(country);
                    } else {
                        destinations.forEach(System.out::println);
                    }
                    break;

                case 3:
                    return;
            }
        }
    }
}
